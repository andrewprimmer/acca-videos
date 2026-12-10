import json, subprocess, sys
SITE="/home/user/andrewprimmer.github.io/teaching/acca"
REPO="andrewprimmer/acca-videos"
def asset(tag, name):
    rel=json.loads(subprocess.check_output(["gh","api",f"repos/{REPO}/releases/tags/{tag}"]))
    a={x["name"]:x["id"] for x in rel["assets"]}
    return subprocess.check_output(["gh","api",f"repos/{REPO}/releases/assets/{a[name]}","-H","Accept: application/octet-stream"]).decode().strip()
course=sys.argv[1]
C=json.load(open(f"{SITE}/{course}/source/course.json"))
code=C["code"]; num=C["num"]; name=C["course"]
out=[]
out+=[f"{name}: full lectures for YouTube", "="*60, "",
"HOW TO UPLOAD (YouTube Studio)",
"1. Create the playlist first: Content > Playlists > New playlist. Title and description below. Visibility: Public.",
"2. Upload: Create > Upload videos, select all 14 .mp4 files from this release at once.",
"3. For each video: paste the Title and Description below, add the thumbnail (Thumbnail > Upload file > the matching -thumbnail.jpg), pick the playlist, choose 'No, it's not made for kids'.",
"4. Subtitles: on the Video elements step, Add subtitles > Upload file > With timing > the matching .srt (language English).",
"5. Visibility: Public. Chapters appear automatically from the timestamps in the description.",
"6. Send the playlist link (and video links) back so they can be embedded on the lecture pages.",
"", "-"*60, "PLAYLIST", "-"*60,
f"Title: {name} (full lectures)",
"Description:",
f"Free full narrated lectures for {C['desc']}. 14 lectures following the ACCA syllabus, each with six two-minute microteach videos, slides and interactive exercises on the course site.",
f"Course site: https://andrewprimmer.com/teaching/acca/{course}/",
"Independent study material; not produced or endorsed by ACCA.", ""]
for n in range(1,15):
    L=json.load(open(f"{SITE}/{course}/source/lectures/L{n:02d}.json"))
    m=L["meta"]; oc=L.get("content",{}).get("outcomes",[])
    base=f"{code}-Lecture-{n:02d}"
    ch=asset(f"{course}-lectures", f"{base}-chapters.txt")
    title=f"{num} Lecture {n}: {m['short']} | {name.replace(num+' ','')}"
    if len(title)>100: title=f"{num} Lecture {n}: {m['short']}"[:100]
    d=[m["summary"], ""]
    if oc: d+=["By the end you should be able to:"]+[f"- {o}" for o in oc]+[""]
    d+=["Chapters:", ch, "",
        f"Lecture page with microteaches, slides and exercises: https://andrewprimmer.com/teaching/acca/{course}/lecture-{n:02d}.html",
        f"Full course: https://andrewprimmer.com/teaching/acca/{course}/",
        f"Syllabus areas: {m.get('ch','')}", "",
        "Independent study material; not produced or endorsed by ACCA."]
    out+=["-"*60, f"LECTURE {n}", "-"*60,
        f"Video file: {base}.mp4", f"Thumbnail: {base}-thumbnail.jpg", f"Subtitles: {base}.srt",
        f"Title: {title}", "Description:", *d, "",
        f"Tags: ACCA, {num}, {name.replace(num+' ','')}, {m['short']}, ACCA exam, accounting", ""]
open(f"/tmp/ud/{code}-upload-details.txt","w").write("\n".join(out)+"\n")
print(code, len(out))
