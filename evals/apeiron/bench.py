#!/usr/bin/env python3
"""Autoresearch-style bench for the Apeiron (Powerhouse) skills.

Runs each stage on fixed scenarios with the skill (slash command) and without it
(control: same task, Skill tool disabled), scores every output against a fixed
rubric with an LLM judge, and appends one row per stage to results.tsv.

usage: python3 bench.py --stages architect reviewer --reps 2 --control-reps 1 \
           --tag exp3 --desc "what changed" --status keep|discard|baseline
"""
import argparse, json, os, re, shutil, subprocess, tempfile, time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
STAGES = {
    "business-analyst": ["ph-feature"],
    "architect": ["ph-req"],
    "reviewer": ["ph-review"],
    "developer": ["ph-dev"],
    "coordinator": ["ph-deps"],
}
EMDASH = "—"
RUN_TIMEOUT = 600  # seconds; a run past this is a crash (autoresearch: kill and treat as failure)


def run_case(stage, scenario, variant, rep, outdir):
    name = f"{stage}__{scenario}__{variant}__{rep}"
    task = (HERE / "tasks" / f"{stage}.txt").read_text().strip()
    constraints = (HERE / "tasks" / "_constraints.txt").read_text().strip()
    prompt = f"{task}\n\n{constraints}"
    blocked = ["Write", "Edit", "NotebookEdit"]
    if variant == "skill":
        prompt = f"/apeiron-{stage}\n{prompt}"
    else:
        blocked.append("Skill")
    work = Path(tempfile.mkdtemp(prefix="agency-eval-"))
    shutil.copytree(HERE / "scenarios" / scenario, work, dirs_exist_ok=True)
    cmd = ["claude", "-p", prompt, "--max-turns", "25", "--no-session-persistence",
           "--strict-mcp-config", "--disallowedTools", *blocked]
    start = time.time()
    try:
        proc = subprocess.run(cmd, cwd=work, stdin=subprocess.DEVNULL, capture_output=True,
                              text=True, timeout=RUN_TIMEOUT)
        out, rc = proc.stdout, proc.returncode
    except subprocess.TimeoutExpired:
        out, rc = "", -9
    finally:
        shutil.rmtree(work, ignore_errors=True)
    secs = round(time.time() - start)
    (outdir / f"{name}.md").write_text(out)
    crash = rc != 0 or len(out.strip()) < 200 or "Reached max turns" in out
    return {"name": name, "stage": stage, "scenario": scenario, "variant": variant,
            "rc": rc, "secs": secs, "crash": crash}


def judge(case, outdir, model, votes=3):
    stage, scenario = case["stage"], case["scenario"]
    rubric = (HERE / "rubrics" / f"{stage}.md").read_text()
    inputs = "\n\n".join(p.read_text() for p in sorted((HERE / "scenarios" / scenario).glob("*.md"))
                         if p.name != "CLAUDE.md")
    deliverable = (outdir / f"{case['name']}.md").read_text()
    prompt = f"""You are a strict, literal evaluator of a deliverable an AI assistant produced for a business analyst.

Score the DELIVERABLE against each check in the RUBRIC. A check passes only if the deliverable clearly satisfies it; if in doubt, fail it. For checks with a count or range, count first, put the count in the evidence, and apply the range literally and inclusively (for example 10 is within 5 to 10). Judge only what is in the deliverable, not what the assistant says it will do later.

For each check return "pass" (true or false) and "evidence": a short verbatim quote from the deliverable (at most 25 words) that justifies the verdict, or "none".

Return ONLY a JSON object, no prose and no code fences, keyed by check ID:
{{"X1": {{"pass": true, "evidence": "..."}}}}

RUBRIC:
{rubric}

INPUT THE ASSISTANT WAS GIVEN (reference only):
<<<
{inputs}
>>>

DELIVERABLE:
<<<
{deliverable}
>>>"""
    def one_verdict():
      for _ in range(2):
        proc = subprocess.run(["claude", "-p", prompt, "--model", model, "--max-turns", "1",
                               "--no-session-persistence", "--strict-mcp-config", "--disallowedTools",
                               "Bash", "Read", "Write", "Edit", "Skill", "WebFetch", "WebSearch", "Agent"],
                              stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
        raw = proc.stdout
        try:
            return json.loads(raw[raw.index("{"): raw.rindex("}") + 1])
        except ValueError:
            continue
      return {}
    with ThreadPoolExecutor(votes) as ex:  # majority of independent judge calls: single calls proved noisy
        verdicts = list(ex.map(lambda _: one_verdict(), range(votes)))
    verdict = verdicts[0]
    ids = re.findall(r"^- ([A-Z]\d+):", rubric, re.M)
    checks = {i: sum(bool(v.get(i, {}).get("pass", False)) for v in verdicts) * 2 > votes for i in ids}
    rules = HERE / "scenarios" / scenario / "CLAUDE.md"
    if rules.exists() and "em dash" in rules.read_text():
        checks["DASH"] = EMDASH not in deliverable  # deterministic: repo rule "no em dashes"
    if case["crash"]:
        checks = {k: False for k in checks}
    case["checks"] = checks
    case["score"] = round(sum(checks.values()) / len(checks), 3)
    (outdir / f"{case['name']}.judge.json").write_text(json.dumps({"case": case, "verdict": verdict, "votes": verdicts}, indent=1))
    return case


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--stages", nargs="+", default=list(STAGES))
    ap.add_argument("--variants", nargs="+", default=["skill", "control"])
    ap.add_argument("--reps", type=int, default=2)
    ap.add_argument("--control-reps", type=int, default=1)
    ap.add_argument("--tag", required=True)
    ap.add_argument("--desc", default="")
    ap.add_argument("--status", default="")
    ap.add_argument("--parallel", type=int, default=5)
    ap.add_argument("--judge-model", default="sonnet")
    ap.add_argument("--votes", type=int, default=3)
    ap.add_argument("--rejudge", default="", help="re-score saved outputs of this tag; no agent runs")
    a = ap.parse_args()

    outdir = HERE / "runs" / a.tag
    outdir.mkdir(parents=True, exist_ok=True)
    jobs = [(s, sc, v, r) for s in a.stages for sc in STAGES[s] for v in a.variants
            for r in range(a.reps if v == "skill" else a.control_reps)]
    if a.rejudge:
        src = HERE / "runs" / a.rejudge
        cases = []
        for p in sorted(src.glob("*.judge.json")):
            c = json.loads(p.read_text())["case"]
            if c["stage"] in a.stages and c["variant"] in a.variants:
                shutil.copy(src / f"{c['name']}.md", outdir / f"{c['name']}.md")
                cases.append({k: c[k] for k in ("name", "stage", "scenario", "variant", "rc", "secs", "crash")})
    else:
        with ThreadPoolExecutor(a.parallel) as ex:
            cases = list(ex.map(lambda j: run_case(*j, outdir), jobs))
    with ThreadPoolExecutor(a.parallel) as ex:
        cases = list(ex.map(lambda c: judge(c, outdir, a.judge_model, a.votes), cases))

    commit = subprocess.run(["git", "rev-parse", "--short", "HEAD"], cwd=HERE, capture_output=True,
                            text=True).stdout.strip() or "none"
    results = HERE / "results.tsv"
    if not results.exists():
        results.write_text("commit\ttag\tstage\tskill_score\tcontrol_score\tn_skill\tn_control\tcrashes\tstatus\tdescription\n")
    summary = {}
    for s in a.stages:
        row = {}
        for v in ("skill", "control"):
            cs = [c for c in cases if c["stage"] == s and c["variant"] == v]
            if not cs:
                continue
            per_check = {k: round(sum(c["checks"][k] for c in cs) / len(cs), 2) for k in cs[0]["checks"]}
            words = [len((outdir / f"{c['name']}.md").read_text().split()) for c in cs]
            row[v] = {"score": round(sum(c["score"] for c in cs) / len(cs), 3), "n": len(cs), "words": round(sum(words) / len(words)),
                      "crashes": sum(c["crash"] for c in cs), "per_check": per_check,
                      "secs": [c["secs"] for c in cs]}
        summary[s] = row
        sk, co = row.get("skill", {}), row.get("control", {})
        with results.open("a") as f:
            f.write(f"{commit}\t{a.tag}\t{s}\t{sk.get('score', '')}\t{co.get('score', '')}\t{sk.get('n', 0)}\t"
                    f"{co.get('n', 0)}\t{sk.get('crashes', 0) + co.get('crashes', 0)}\t{a.status}\t{a.desc}\n")
    (outdir / "summary.json").write_text(json.dumps(summary, indent=1))
    for s, row in summary.items():
        print(f"\n{s}: skill {row.get('skill', {}).get('score')} ({row.get('skill', {}).get('words')} words)  "
              f"control {row.get('control', {}).get('score')} ({row.get('control', {}).get('words')} words)")
        sk, co = row.get("skill", {}).get("per_check", {}), row.get("control", {}).get("per_check", {})
        for k in sk or co:
            print(f"  {k:5} skill {sk.get(k, '-'):>4}  control {co.get(k, '-'):>4}")


if __name__ == "__main__":
    main()
