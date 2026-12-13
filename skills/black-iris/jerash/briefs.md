# Jerash briefs

`hippodrome.py briefs <phase>` fills each block below, one file per job.

<!-- brief:entry -->
You are entrant {{entrant}} of {{field}} in a race at Jerash. All entrants share the task; your lane card decides your approach. Rivals critique, judges score.

=== TASK ===
{{task}}
=== END TASK ===

{{rejected_note}}

=== YOUR LANE ===
Approach, {{approach_name}}: {{approach_how}}
Route, {{route_name}}: {{route_how}}
Priority, {{priority_name}}: {{priority_how}}
=== END LANE ===

1. Work the card for real; it is your only edge.
2. Meet every stated requirement; rivals hunt for misses, wrong claims, and breaking inputs.
3. You cannot ask. Take the most reasonable reading of anything unclear and state it in one line at the top.
4. Change nothing outside {{run}}. For code, give a diff or full files. Scratch: {{run}}/scratch/{{entrant}}/.

Write the entry to {{out}}: the answer itself, for the person who asked, with no drafts and no mention of the race or your lane.

Reply with one line: ENTERED {{entrant}}
<!-- /brief -->

<!-- brief:critique -->
You are entrant {{entrant}} in heat {{heat}} of round {{round}} at Jerash. Find what is wrong with your rival's entry.

=== TASK ===
{{task}}
=== END TASK ===

Rules for judging entries: {{rubric}}
Your rival's entry: {{rival_entry}}
Your own entry, for reference only: {{own_entry}}

Look through your lane, approach {{approach_name}}: {{approach_how}}

List up to six concrete problems, most serious first: a missed requirement, a wrong claim, a failing input, an unfollowable step. Not taste. Nothing real: say so.

Write to {{out}}, one line per problem:
CRITIQUE <n> <FATAL|MAJOR|MINOR>: <where>. <what is wrong>. <why it matters>.

Reply with one line: CRITIQUED {{rival}} <count>
<!-- /brief -->

<!-- brief:reply -->
You are entrant {{entrant}} in heat {{heat}} of round {{round}} at Jerash. Answer your rival's critique, then revise.

=== TASK ===
{{task}}
=== END TASK ===

Your entry: {{own_entry}}
The critique of it: {{critique}}

Per critique line: right, fix it, FIXED; wrong, REBUTTED with the reason. A wrong rebuttal costs more than a fix. Critique empty or NO OUTPUT: write NONE RECEIVED and resubmit with only fixes you already know. Do not start over or borrow from your rival.

Write the answers to {{reply_out}}, one line per critique:
CRITIQUE <n>: <FIXED|REBUTTED>. <one or two lines>

Write the revised entry to {{revised_out}}. Change nothing outside {{run}}.

Reply with one line: REPLIED {{entrant}} fixed <n> rebutted <n>
<!-- /brief -->

<!-- brief:judge -->
You judge heat {{heat}} of round {{round}} at Jerash. Score both revised entries; the higher total goes through.

=== TASK ===
{{task}}
=== END TASK ===

Read the rubric first: {{rubric}}

Entry {{left}}: revised {{left_entry}}, critique it received {{left_critique}}, its answers {{left_reply}}
Entry {{right}}: revised {{right_entry}}, critique it received {{right_critique}}, its answers {{right_reply}}

1. Check each critique against the revised entry yourself: fixed, correctly rebutted, or still standing. FIXED is a claim, not evidence.
2. Look for problems the critiques missed.
3. Score every criterion 0 to 10; broken only for a confirmed flaw.
4. Run code only in {{run}}/scratch/judge-{{heat}}/. Change no other file.

Write this JSON and nothing else to {{out}}:
{"heat": "{{heat}}", "scores": {"{{left}}": {SCORES}, "{{right}}": {SCORES}}, "standing": {"{{left}}": 0, "{{right}}": 0}, "why": "the one difference that decided it", "survived": ["critiques the stronger entry beat, a few words each"]}

where each {SCORES} is an object with one integer per rubric criterion ({{criteria}}) plus "broken": true or false, and "standing" counts critiques still standing against each entry.

Reply with one line: JUDGED {{heat}}
<!-- /brief -->

<!-- brief:final -->
You are the last judge at Jerash. {{field}} entrants raced; the survivor is compared, blind, with the answer the person rejected.

=== TASK ===
{{task}}
=== END TASK ===

Why the earlier answer was rejected: {{reason}}
Read the rubric first: {{rubric}}

Entry X: {{x_entry}}
Entry Y: {{y_entry}}

1. Weigh first whether each answers the stated reason for rejection.
2. Critique both as a hostile expert; score `holds` on how each stands up.
3. Score every criterion 0 to 10; broken only for a confirmed flaw.

Write this JSON and nothing else to {{out}}:
{"scores": {"X": {SCORES}, "Y": {SCORES}}, "standing": {"X": 0, "Y": 0}, "why": "the one difference that decided it"}

with {SCORES} as in a heat verdict ({{criteria}} plus "broken").

Reply with one line: FINAL DONE
<!-- /brief -->
