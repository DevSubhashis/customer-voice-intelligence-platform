"""Execute all notebooks in separate namespaces from project root; source data stays unchanged."""
from pathlib import Path
import contextlib, io, json, os, sys, time, traceback
from datetime import datetime, timezone
os.environ.setdefault("MPLBACKEND","Agg")
os.environ.setdefault("OMP_NUM_THREADS","1")
os.environ.setdefault("OPENBLAS_NUM_THREADS","1")
os.environ.setdefault("MKL_NUM_THREADS","1")
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
out=ROOT/"validation";out.mkdir(exist_ok=True)
status=[]
for p in sorted((ROOT/"notebooks").glob("*.ipynb")):
    if p.name.startswith("12_"): continue
    n=json.loads(p.read_text(encoding="utf-8")); ns={"__name__":"__main__"}; log=io.StringIO(); start=time.perf_counter(); count=0; ok=True
    try:
        with contextlib.redirect_stdout(log),contextlib.redirect_stderr(log):
            for cell in n["cells"]:
                if cell["cell_type"]!="code": continue
                count+=1
                exec(compile("".join(cell["source"]),f"{p.name}:cell-{count}","exec"),ns)
    except Exception:
        traceback.print_exc(file=log);ok=False
    finally:
        plt.close("all")
    (out/(p.stem+".log")).write_text(log.getvalue(),encoding="utf-8")
    status.append(dict(notebook=p.name,code_cells=count,status="PASS" if ok else "FAIL",seconds=round(time.perf_counter()-start,3)))
    (out/"pipeline_run.json").write_text(json.dumps({"method":"Fresh sequential execution of notebook code cells in separate Python namespaces; not a Jupyter UI test","steps":status},indent=2),encoding="utf-8")
    print(status[-1],flush=True)
    if not ok:sys.exit(1)
print("Pipeline complete; run Activity 12 validation separately.",flush=True)
