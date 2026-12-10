#!/bin/bash
# Copies rendered short videos from workflow artifacts into $COURSE/ and
# updates $COURSE/durations.json and $COURSE/lecture-durations.json.
set -e
ART=$1; D=$COURSE; mkdir -p $D/videos $D/posters
shopt -s nullglob
for f in $ART/micro-*/videos/*.mp4 $ART/micro-*/*.mp4; do cp "$f" $D/videos/; done
for f in $ART/micro-*/posters/*.jpg $ART/micro-*/*.jpg; do cp "$f" $D/posters/; done
python3 - "$D" "$ART" <<'PY'
import json, os, glob, subprocess, sys
d, art = sys.argv[1:3]
dur = {}
for f in sorted(glob.glob(os.path.join(d, "videos", "*.mp4"))):
    vid = os.path.basename(f)[:-4].replace("-", ".", 1)
    s = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f], capture_output=True, text=True).stdout.strip()
    try: dur[vid] = round(float(s), 1)
    except ValueError: pass
dur = dict(sorted(dur.items(), key=lambda kv: [int(x) for x in kv[0].split(".")]))
json.dump(dur, open(os.path.join(d, "durations.json"), "w"), indent=1)
lp = os.path.join(d, "lecture-durations.json")
ld = json.load(open(lp)) if os.path.exists(lp) else {}
for f in glob.glob(os.path.join(art, "lecture-*", "lecture-durations.json")): ld.update(json.load(open(f)))
json.dump(dict(sorted(ld.items(), key=lambda kv: int(kv[0]))), open(lp, "w"), indent=1)
print(d, len(dur), "short videos,", len(ld), "full lectures")
PY
big=$(find $D -type f -size +95M); [ -z "$big" ] || { echo "Too big for GitHub: $big"; exit 1; }
