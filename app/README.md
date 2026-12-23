# EMSphInx Remote: shared code

The app's code, used by both the [Mac app](../mac/README.md) and the [Windows app](../windows/README.md):

- `emsphinx_remote.py`: the local web server and everything it does on the cluster
- `ui.html`: the page it shows in the browser
- `preview.py`: IPF / phase map and pattern previews
- `osc2ang.py`: OIM `.osc` to `.ang` converter

Windows-only parts live in `../windows` (`jpgscan.py`, for scans stored as a folder of images). Things that differ
between the two apps are switched on `sys.platform` inside `emsphinx_remote.py`.
