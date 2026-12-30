# FoundDesk - Team 16

## Flow
PR: tests, Terraform checks, package. Merge to main: Terraform plan/apply, Blob upload, VM deploy, smoke test.

## Access to the app and Grafana
    ssh -i <key> -N -L 8081:127.0.0.1:80 -L 3000:127.0.0.1:3000 azureuser@<VM-IP>

## Identities
- founddesk16-github-identity-abi: GitHub Actions (OIDC). Created by the team with trainer permission.
- found_desk_abi: VM identity for artifact download.

## Recovery
Actions > FoundDesk Rollback > Run workflow (main) > enter release ID.
Measured rollback run: 58 seconds (1.0.0-5-6222c02). Redeployed 2.0.0-9-134fadb.

## Alert test (30 Dec 2026, UTC)
Nginx stopped 09:21:25, start command 09:50:37 to 09:51:13. FoundDeskDown fired.

## Known limitations
- The infrastructure and VM were first applied manually, not through the pipeline.
- Changes to VM identity and VM agent update setting are ignored by Terraform.
- Actions are pinned by version tag, not commit SHA.

## Cleanup
After trainer review: deallocate the VM, then run a trainer-approved terraform destroy.

## Workflow runs
- FoundDesk CI-CD #14 push success 6762fdf: https://github.com/admin105-sudo/capstone/actions/runs/52732147781
- FoundDesk CI-CD #13 pull_request success a7ff710: https://github.com/admin105-sudo/capstone/actions/runs/52731897164
- FoundDesk Rollback #2 workflow_dispatch success 99d4651: https://github.com/admin105-sudo/capstone/actions/runs/52729021573
- FoundDesk Rollback #1 workflow_dispatch success 99d4651: https://github.com/admin105-sudo/capstone/actions/runs/52728186972
- FoundDesk CI-CD #12 push success 99d4651: https://github.com/admin105-sudo/capstone/actions/runs/52726809829
- FoundDesk CI-CD #11 pull_request success 4012839: https://github.com/admin105-sudo/capstone/actions/runs/52726376571
- FoundDesk CI-CD #10 pull_request failure 48d7ece: https://github.com/admin105-sudo/capstone/actions/runs/52717449046
- FoundDesk CI-CD #9 push success 134fadb: https://github.com/admin105-sudo/capstone/actions/runs/52695754419
- FoundDesk CI-CD #8 pull_request success 9eaeca6: https://github.com/admin105-sudo/capstone/actions/runs/52695559719
- FoundDesk CI-CD #7 push failure f82b70e: https://github.com/admin105-sudo/capstone/actions/runs/52688677169
- FoundDesk CI-CD #6 pull_request success b55ec90: https://github.com/admin105-sudo/capstone/actions/runs/52682425125
- FoundDesk CI-CD #5 push success 6222c02: https://github.com/admin105-sudo/capstone/actions/runs/52526689260
- FoundDesk CI-CD #4 pull_request success ec5cdaa: https://github.com/admin105-sudo/capstone/actions/runs/52524743929
- FoundDesk CI-CD #3 pull_request success a944023: https://github.com/admin105-sudo/capstone/actions/runs/52494498848
- FoundDesk CI-CD #2 pull_request success 7ad53b9: https://github.com/admin105-sudo/capstone/actions/runs/52488312405
- FoundDesk CI-CD #1 pull_request success db26a93: https://github.com/admin105-sudo/capstone/actions/runs/52477743556

## Artifact checksums (SHA-256)
- 6b03b78a67307e43e64c469ca46741cd6937c19e2f401ceac36e686364f38fa7  founddesk-1.0.0-5-6222c02.zip
- ae877a2a77649063893ac0c0969f72ecc84b48437c546e8658537fdbfce4c652  founddesk-2.0.0-12-99d4651.zip
- 1c8a54036ec68cb6132e3d603b8393c7277d50104cbda8eaf7f8a4356b532ef4  founddesk-2.0.0-14-6762fdf.zip
- 97a962842d468eb47083678a9ddd9a283f9eed194f30bd0ab0bd577137702c07  founddesk-2.0.0-9-134fadb.zip

## Team contribution
- Abinaya P: Terraform, CI/CD, monitoring, v2 feature, failure and rollback testing.

## Failure notes
- Run #7: v2 deploy failed; v1 stayed live. Fixed by ignoring identity drift in Terraform (run #9 deployed v2).
- Run #10: intentional test failure; PR closed without merge.
