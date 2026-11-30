import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { matchesKey } from "@earendil-works/pi-tui";
import { homedir } from "node:os";
import { join } from "node:path";
import { installVoiceEverywhere } from "./bridge.mjs";

export default async function voiceEverywhere(pi: ExtensionAPI) {
  // Load the managed package once through this adapter. Its own extension
  // resource is disabled in settings, but npm still manages its installation.
  const voicePath = join(homedir(), ".pi/agent/npm/node_modules/@earendil-works/pi-voice/index.ts");
  const { default: voice } = await import(voicePath);
  installVoiceEverywhere(pi, voice, matchesKey);
}
