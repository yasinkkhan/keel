# W93.2 - enact record

Reversible: none - a signal ends once, and a public issue cannot be unpublished.
Observable: yes - `gh issue view` on both repos, and the signal store.

## The naming answer (spec section 7, check C9)

Put at the human gate on 2026-12-02, after verify round 3, with option A recommended (allow the name
`keel` in reports from this machine, in place of the code `proj-b2d2d609`). Answered 2026-12-03 at
05:52 -05:00 (hook stamp `[05:52 SAPST]`, read back as 2026-12-03T05:52:37-0500 by `date` on
receipt): "proceed with recommendation". So step 1 runs `signals-name -Project keel -Allow` before any
signal is filed.

## Approval of the texts and acts

Put at the human gate with option A recommended (approve all 15 as written; the four verify-round-3
notes left as they are). Answered 2026-12-03 at 05:53 -05:00 (hook stamp `[05:53 SAPST]`, read back
as 2026-12-03T05:53:42-0500): "proceed with recommendation". Human gate recorded APPROVED at
2026-12-03T05:53:45.

The approved texts are the marked blocks of `record/W93/W93.2-judgement.md` with git blob
`59411517bbb75a2f4856b9da8a311f752169d892`; the driver run is
`progress/phases/W93.2/artifacts/enact-driver.ps1`, blob `59775a26935b51cc6cbabd30b284ba386ccae947`.
The driver reads every text from those blocks and from nowhere else.

## Acts, in order

Each entry: the step, the driver's exit code, and the lines that settle it.


1. `-Step naming -AllowName`: exit 0. "Project 'keel': published reports and sightings sent from
   this machine now name it by name, in place of its code proj-b2d2d609." `project-codes.json`:
   `nameAllowed: true`, `allowedAt: 2026-12-03T05:54:10`.
2. For each re-filed signal, `file`, `preview`, `push`, `resolve`, each exit 0; every preview printed
   "preview MATCHES the approved title, detail and evidence; FINDINGS: 0." and is saved beside this
   file as `push-preview-<new id>.txt`.

| Old | New | Public issue (yasinkkhan/keel) | Old issue closed (yasinkkhan/keel-records) |
|---|---|---|---|
| S0076 | S0174 | #9 | #78 |
| S0084 | S0175 | #10 | #85 |
| S0094 | S0176 | #11 | #95 |
| S0097 | S0177 | #12 | #98 |
| S0100 | S0178 | #13 | #101 |
| S0102 | S0179 | #14 | #103 |
| S0109 | S0180 | #15 | #110 |
| S0110 | S0181 | #16 | #111 |
| S0119 | S0182 | #17 | #120 |
| S0130 | S0183 | #18 | #140 |
| S0134 | S0184 | #19 | #144 |
| S0135 | S0185 | #20 | #145 |
| S0136 | S0186 | #21 | #146 |
| S0138 | S0187 | #22 | #147 |

3. `-Step resolve -Id S0137`: exit 0, "Signal S0137 -> REJECTED", "Closed issue #154 on
   yasinkkhan/keel-records."

No `signals-push` ran without `-Id`; nothing new was pushed to `yasinkkhan/keel-records`;
`signals-target` was not touched. The full driver output is in the machine-local
`~/.keel/projects/keel/phases/W93.2/scratch/enact-log.txt`.

## Read back after the acts (C7, C8, C9)

`python postenact.py` (machine-local scratch), exit 0: for each old record, the store's `state` and
`resolvedAs`; its old issue's state and last comment (`gh issue view <n> -R yasinkkhan/keel-records
--json state,comments`), which must hold the approved resolution, and for a REFILED one begin
`Resolved as REFILED into <new id> (<new issue url>): `; for each new signal, its store record and
its published issue (`gh issue view <n> -R yasinkkhan/keel --json title,body,state`), whose title
must equal `[signal:<kind>] <approved title>` and whose body must hold the approved detail and
evidence, whitespace-flattened, and the line "filed from project `keel`". Output:

```
C9 project-codes keel: nameAllowed True allowedAt 2026-12-03T05:54:10
OK   S0076 state=REFILED resolvedAs=REFILED oldissue#78 CLOSED comment-holds-resolution=True -> S0174 state=OPEN project=keel phase=W93.2 issue=keel#9 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0084 state=REFILED resolvedAs=REFILED oldissue#85 CLOSED comment-holds-resolution=True -> S0175 state=OPEN project=keel phase=W93.2 issue=keel#10 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0094 state=REFILED resolvedAs=REFILED oldissue#95 CLOSED comment-holds-resolution=True -> S0176 state=OPEN project=keel phase=W93.2 issue=keel#11 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0097 state=REFILED resolvedAs=REFILED oldissue#98 CLOSED comment-holds-resolution=True -> S0177 state=OPEN project=keel phase=W93.2 issue=keel#12 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0100 state=REFILED resolvedAs=REFILED oldissue#101 CLOSED comment-holds-resolution=True -> S0178 state=OPEN project=keel phase=W93.2 issue=keel#13 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0102 state=REFILED resolvedAs=REFILED oldissue#103 CLOSED comment-holds-resolution=True -> S0179 state=OPEN project=keel phase=W93.2 issue=keel#14 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0109 state=REFILED resolvedAs=REFILED oldissue#110 CLOSED comment-holds-resolution=True -> S0180 state=OPEN project=keel phase=W93.2 issue=keel#15 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0110 state=REFILED resolvedAs=REFILED oldissue#111 CLOSED comment-holds-resolution=True -> S0181 state=OPEN project=keel phase=W93.2 issue=keel#16 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0119 state=REFILED resolvedAs=REFILED oldissue#120 CLOSED comment-holds-resolution=True -> S0182 state=OPEN project=keel phase=W93.2 issue=keel#17 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0130 state=REFILED resolvedAs=REFILED oldissue#140 CLOSED comment-holds-resolution=True -> S0183 state=OPEN project=keel phase=W93.2 issue=keel#18 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0134 state=REFILED resolvedAs=REFILED oldissue#144 CLOSED comment-holds-resolution=True -> S0184 state=OPEN project=keel phase=W93.2 issue=keel#19 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0135 state=REFILED resolvedAs=REFILED oldissue#145 CLOSED comment-holds-resolution=True -> S0185 state=OPEN project=keel phase=W93.2 issue=keel#20 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0136 state=REFILED resolvedAs=REFILED oldissue#146 CLOSED comment-holds-resolution=True -> S0186 state=OPEN project=keel phase=W93.2 issue=keel#21 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
OK   S0137 state=REJECTED resolvedAs=REJECTED oldissue#154 CLOSED comment-holds-resolution=True
OK   S0138 state=REFILED resolvedAs=REFILED oldissue#147 CLOSED comment-holds-resolution=True -> S0187 state=OPEN project=keel phase=W93.2 issue=keel#22 OPEN title=True detail=True evidence=True projline=True comment-form=True allowedAt<created=True
signals filed in W93.2: 14 without issue: []
rows read 15 fails 0
```

`signals-target` after the acts: `yasinkkhan/keel-records`. `signals-name`, line for keel: `keel  proj-b2d2d609  name allowed since 2026-12-03T05:54:10`.
