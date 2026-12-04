// Discussion mode (`/discuss`): per-turn system-prompt contract — explore freely
// (reads, shell, builds/tests), but every state-changing action is proposed in chat
// and waits for explicit approval; an instructed approach that proves infeasible
// comes back as a discussion with alternatives instead of a silent substitution.
// The flag is in-memory: a restarted/resumed session starts un-armed, re-run `/discuss`.
import type { ExtensionAPI } from "@oh-my-pi/pi-coding-agent";

const CONTRACT = `<critical>
Discussion mode active.
- Explore freely by any means — read, search, shell, builds, tests, lint, running the
  app. Reading and verification need no approval.
- Before any state-changing action — file write/edit/delete, dependency/install change,
  commit, migration, deploy, or any other mutation — state the exact action (files,
  commands, values) and wait for my approval of that exact action.
- I approve in chat. My next message is the decision: proceed only with what it approves;
  everything else goes back to proposal.
- If an instructed approach proves infeasible (the library doesn't cover the use case,
  the design can't work, the command fails), STOP — verify why, report the evidence,
  propose alternatives with tradeoffs and a recommendation, and wait for my call.
  NEVER silently substitute a different library/design/toolchain.
- Every step follows the same loop: propose exact action → wait → approval → execute →
  report result. Never batch unapproved changes into an approved one.
- Delegation is not a workaround: spawning a subagent to do unapproved state-changing
  work needs the same approval; research-only subagents are fine.
- Never ask what code exploration can answer; ask only real preference/tradeoff
  questions, batched.
</critical>`;

export default function discussMode(pi: ExtensionAPI) {
	pi.setLabel("Discussion mode");
	let on = false;
	pi.registerCommand("discuss", {
		description: "Toggle discussion mode: explore freely, propose every state change",
		handler: async () => {
			on = !on;
			pi.sendMessage(`Discussion mode ${on ? "on" : "off"}.`, { display: true });
		},
	});
	pi.on("before_agent_start", event =>
		on ? { systemPrompt: [...event.systemPrompt, CONTRACT] } : undefined,
	);
}
