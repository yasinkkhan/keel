# Enact record - W100.1

Reversible: partial
Observable: yes

The act: a push of one commit to `main` on `origin`.

- Commit `00df2ac`, "W100.1: a script that measures what a session carries, and the figures before", 34 files:
  the script, its four fixture files, the record, `.gitattributes`, the spec's two SUPERSEDED lines, the
  rebuilt index and this phase's progress files.
- Approved by the operator at the human gate on 2026-12-27, in the words "approve as it stands", on the
  change set as presented there.
- Before the push, `git ls-remote origin refs/heads/main` gave `a334d11fef97d51076c752a9bb2bc3e1b8ef6bfc`,
  the commit this work was based on, so nothing on the remote was overwritten.
- `git push origin main` exited 0.
- After it, `git ls-remote origin refs/heads/main` gave `00df2ac348e16657c63c862f4ec7f1ae7ff34bb8`, the same
  as `git rev-parse HEAD`.

Reversible in part: a later commit can correct or revert the change, but the pushed commit stays in the
remote's history. Observable: the remote's answer above.

No text in this act names a person beyond the commit's author fields, and nothing was sent anywhere but
the project's own remote.
