r"""Start POBG (PoE2 data and build tools, an MCP server on stdio) with this package's Python.

    Claude Code:  claude mcp add --scope user pobg -- "<package>\PoB\python\python.exe" "<package>\PoB\pobg\run_pobg.py"
"""
import os
import runpy
import sys
from pathlib import Path

here = Path(__file__).resolve().parent
pob = here.parent
lib = here / "lib"
sys.path[:0] = [str(here), str(lib), str(lib / "win32"), str(lib / "win32" / "lib"), str(pob / "backend" / "scripts")]
os.environ.setdefault("POBG_ZH", "cn")
os.environ.setdefault("POBG_DATA_DIR", str(here / "data" / "zh_cn"))  # its manifest.json: the version tool
os.environ.setdefault("POE2_ASSISTANT_BACKEND", str(pob / "backend" / "scripts"))
os.environ.setdefault("POE2_ASSISTANT_ENGINE", str(pob))
os.environ.setdefault("POE2_ASSISTANT_POB_USER_DIR", str(pob))
os.chdir(here)
runpy.run_module("assistant_mcp", run_name="__main__", alter_sys=True)
