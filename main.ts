// Nine Seconds — entrypoint for the make.fun bounty
// "Nine seconds before the deadline" (post-x-nine-seconds-before-the-20261129-0600).
//
// The entry itself is a 10-second vertical video (nine-seconds.mp4, rendered by
// build-video.sh) that the entrant posts natively on X with the caption in
// caption.txt. This program is the runnable piece of the entry: it prints the
// exact caption to post and writes it, together with the video's metadata,
// into the output directory so a grader can verify the pair matches.

import { readFileSync, writeFileSync, mkdirSync } from "node:fs";
import { dirname, join } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));

function readRepoFile(name: string): string {
  return readFileSync(join(here, name), "utf8");
}

const caption = readRepoFile("caption.txt").trimEnd();
const meta = JSON.parse(readRepoFile("video-meta.json"));

// The post only counts if its text carries the play code; fail loudly here
// rather than letting a mismatched caption reach X.
if (!caption.includes(meta.play_code)) {
  console.error(`caption is missing the play code ${meta.play_code}`);
  process.exit(1);
}

console.log(caption);
console.log("");
console.log(`video: ${meta.file} (${meta.width}x${meta.height}, ${meta.duration_seconds}s)`);

function describeVideo(m: Record<string, unknown>): string {
  return [
    `file: ${m.file}`,
    `competition: ${m.competition}`,
    `format: ${m.width}x${m.height} @ ${m.frame_rate}fps, ${m.duration_seconds}s`,
    `codecs: ${m.video_codec} + ${m.audio_codec}`,
    `play code: ${m.play_code}`,
  ].join("\n");
}

const outDir = process.env.MAKEFUN_OUTPUT_DIR ?? join(here, "output");
mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, "caption.txt"), caption + "\n");
writeFileSync(join(outDir, "post.txt"), caption + "\n\n" + describeVideo(meta) + "\n");
