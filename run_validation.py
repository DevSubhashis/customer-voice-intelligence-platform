"""Execute Activity 12 after run_pipeline.py, retaining the fresh validation log."""
from pathlib import Path
import contextlib, json, os, sys, traceback
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
p=next((ROOT/"notebooks").glob("12_*.ipynb"))
n=json.loads(p.read_text(encoding="utf-8"))
log=ROOT/"validation/activity12_validation.log"
log.parent.mkdir(exist_ok=True)
with log.open("w",encoding="utf-8") as fp:
    try:
        with contextlib.redirect_stdout(fp),contextlib.redirect_stderr(fp):
            ns={"__name__":"__main__"}
            for i,c in enumerate(n["cells"]):
                if c["cell_type"]=="code": exec(compile("".join(c["source"]),f"{p.name}:{i}","exec"),ns)
    except Exception:
        traceback.print_exc(file=fp)
        print("Validation failed, see log",file=sys.stderr);sys.exit(1)
print(log.read_text(encoding="utf-8"))
