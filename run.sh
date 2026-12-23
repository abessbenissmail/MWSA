#!/usr/bin/env bash
# bash run.sh trial   8 entries, to check that everything works
# bash run.sh full    the whole dataset; continues where it stopped
# bash run.sh log     what the run is doing now
# bash run.sh stop    stops the run
cd "$(dirname "$0")" || exit 1
source .venv/bin/activate
running() { pgrep -u "$(id -u)" -f "papermill mwsa_examples.ipynb $1/" > /dev/null; }

case "$1" in
  trial) export MWSA_QUICK=1; folder=work_quick ;;
  full)  unset MWSA_QUICK; folder=work ;;
  log)   for f in work_quick work; do
           [ -f "$f/run.log" ] || continue
           [ "$f" = work ] && name="FULL RUN" || name="TRIAL"
           running "$f" && state="RUNNING" || state="NOT RUNNING"
           echo "===== $name: $state"
           grep -v "^ *$" "$f/run.log" | tail -n 8 | cut -c1-300
         done; exit ;;
  stop)  pkill -u "$(id -u)" -f "papermill mwsa_examples.ipynb" && echo "stopped" || echo "nothing was running"; exit ;;
  *)     echo "use: bash run.sh trial | full | log | stop"; exit 1 ;;
esac

if running "$folder"; then echo "already running: bash run.sh log"; exit 1; fi
mkdir -p "$folder"
export TQDM_MININTERVAL=30 PYTHONUNBUFFERED=1
nohup papermill mwsa_examples.ipynb "$folder/mwsa_examples.ipynb" -k python3 --log-output --no-progress-bar \
  > "$folder/run.log" 2>&1 &
echo "started. Progress: bash run.sh log   Notebook with outputs: $folder/mwsa_examples.ipynb"
