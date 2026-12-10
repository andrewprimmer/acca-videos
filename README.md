# acca-videos

Video files for the free ACCA courses at https://andrewprimmer.com/teaching/acca/,
kept here so the main website stays under GitHub Pages' 1 GB limit.
GitHub Pages serves this repo at https://andrewprimmer.com/acca-videos/.

- `<course>/videos/N-J.mp4`, `<course>/posters/N-J.jpg`: two-minute microteach videos
- `<course>/durations.json`: their lengths, used when building the lecture pages
- Full lecture videos are attached to the release `<course>-lectures` (for YouTube)

## Rendering
Actions tab > "Render ACCA videos" > Run workflow: pick the course and lectures.
All 14 lectures render in parallel; each job takes about one to two hours.
Scripts and narration come from `teaching/acca/<course>/source` in andrewprimmer.github.io.

After a run, rebuild the course pages in the website repo so they point here:

    COURSE=<course> SITE_REPO=/path/to/andrewprimmer.github.io bash scripts/link-site.sh
