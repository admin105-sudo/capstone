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
