# INC-002: Kubernetes Pod Restarts

## Issue
Kubernetes pods showed a restart count of 2.

## Investigation
- Checked Kubernetes events.
- Observed SandboxChanged events.
- Inspected Order Service pod details.
- Previous container exit code: 255.
- Previous container reason: Unknown.
- Previous logs showed successful health checks.
- Logs ended with a graceful "Shutting down" message.

## Findings
The evidence is consistent with Kubernetes recreating pod sandboxes
during a Docker/Kind environment restart.

No application-level exception was found in the available logs.

## Verification
- Order Service: Running and Ready.
- User Service: Running and Ready.
- All four pods: 1/1 Ready.

## Outcome
Services are operational.
The exact underlying trigger for the sandbox recreation
was not established.

## Follow-up Investigation — 27 December 2026

### Additional Symptoms
Earlier Kind node logs showed intermittent image-pull failures:
- Docker Hub registry DNS lookup failures.
- GHCR registry DNS lookup failures.
- AWS ECR registry DNS lookup failures.
- ImagePullBackOff and CrashLoopBackOff events in affected workloads.

### Investigation
- Verified DNS resolution from the Kind control-plane container using `getent hosts`.
- Verified registry HTTPS connectivity using `curl`.
- Docker Hub returned HTTP 401.
- GHCR returned HTTP 401.
- AWS ECR returned HTTP 401.
- Verified CoreDNS pods were Running and Ready.
- Tested containerd image access using `crictl`.
- Successfully verified the Alpine 3.21 image was available through containerd.

### Recovery Verification
- Production order-service pod: Running, 1/1 Ready.
- Production user-service pod: Running, 1/1 Ready.
- Both production deployments: 1/1 Ready and Available.
- Argo CD development application: Synced and Healthy.
- Argo CD production application: Synced and Healthy.

### Findings
Registry DNS resolution, HTTPS connectivity and fresh image retrieval were working during the follow-up investigation.

The earlier registry lookup failures could not be reproduced during verification.

The original cause of the intermittent DNS/image-pull failures remains unconfirmed.

### Outcome
Production workloads are operational and Argo CD reports both applications as Healthy.

No DNS configuration changes or Kubernetes component restarts were performed during this follow-up investigation.

### Preventive Actions
- Monitor CoreDNS restart counts.
- Capture node and container runtime logs if image-pull failures recur.
- Record timestamps and affected image references during future incidents.
- Continue monitoring production pod readiness and restart counts.
