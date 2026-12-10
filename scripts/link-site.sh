#!/bin/bash
# Rebuilds a course's pages in the website repo so its videos load from this repo's
# GitHub Pages site, and removes the video files from the website repo.
# Usage: COURSE=<course> SITE_REPO=<clone of andrewprimmer.github.io> bash scripts/link-site.sh
set -e
VREPO=$(cd "$(dirname "$0")/.." && pwd)
BASE=${VIDEO_BASE:-https://andrewprimmer.com/acca-videos}/$COURSE
eval "$(GITHUB_ENV= bash $VREPO/scripts/acca-setup.sh --no-tts | sed -n 's/^Build folder ready: \(.*\) (\(.*\))$/ROOT=\1; BUILDER=\2/p')"
export AA_ROOT=$ROOT LW_ROOT=$ROOT FM_ROOT=$ROOT ACCA_ROOT=$ROOT
DEST=$SITE_REPO/teaching/acca/$COURSE; SITE=/tmp/site-$COURSE
rm -rf $SITE && cp -r $DEST $SITE && rm -rf $SITE/videos $SITE/posters && mkdir -p $SITE/videos $SITE/posters $ROOT/out $ROOT/lecture_out
cp $VREPO/$COURSE/videos/*.mp4 $SITE/videos/ 2>/dev/null || true
cp $VREPO/$COURSE/posters/*.jpg $SITE/posters/ 2>/dev/null || true
cp $VREPO/$COURSE/durations.json $ROOT/out/durations.json 2>/dev/null || echo '{}' > $ROOT/out/durations.json
cp $VREPO/$COURSE/lecture-durations.json $ROOT/lecture_out/lecture-durations.json 2>/dev/null || echo '{}' > $ROOT/lecture_out/lecture-durations.json
(cd $ROOT && PUBLISH=14 python3 src/$BUILDER $SITE $ROOT)
python3 - "$SITE" "$DEST" "$BASE" <<'PY'
import glob, os, re, sys
site, dest, base = sys.argv[1:4]
for f in glob.glob(os.path.join(site, "*.html")):
    new = open(f).read()
    o = os.path.join(dest, os.path.basename(f))
    if os.path.exists(o):  # keep the live site navigation
        old = re.search(r"<nav\b.*?</nav>", open(o).read(), re.S)
        if old: new = re.sub(r"<nav\b.*?</nav>", lambda m: old.group(0), new, count=1, flags=re.S)
    new = re.sub(r'(src|poster|href)="(videos|posters)/', lambda m: f'{m.group(1)}="{base}/{m.group(2)}/', new)
    open(f, "w").write(new)
PY
rm -rf $SITE/videos $SITE/posters $DEST/videos $DEST/posters
cp -r $SITE/. $DEST/
echo "Linked $COURSE pages to $BASE"
