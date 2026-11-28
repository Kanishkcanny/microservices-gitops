# Day 10: Argo CD Self-Healing Test

## Objective

Verify that Argo CD automatically detects configuration drift and restores Kubernetes resources to the desired state defined in Git.

## Test Environment

- Kubernetes: Kind
- GitOps Tool: Argo CD
- Application: `microservices-dev`
- Namespace: `microservices`

## Test Procedure

1. Verified the desired replica count was 2.
2. Manually scaled the Order Service deployment from 2 replicas to 1.
3. Argo CD detected the configuration drift.
4. Argo CD automatically reconciled the deployment.
5. Verified that the Order Service returned to 2 replicas.

## Verification

**Command:**

```bash
kubectl scale deployment/order-service --replicas=1 -n microservices
```

**Check deployment status:**

```bash
kubectl get deployment order-service -n microservices
```

**Final result:**

- Order Service: 2/2 replicas ready.
- User Service: 2/2 replicas ready.
- Argo CD application: `microservices-dev`.
- Sync Status: Synced.
- Health Status: Healthy.

**Argo CD configuration:**

- Automated Sync: Enabled.
- Prune: Enabled.
- Self-Heal: Enabled.

## Production Environment Verification

The production application was checked separately.

- Application: `microservices-prod`
- Sync Status: Synced.
- Health Status: Healthy.
- Order Service: 1/1 replica ready.
- User Service: 1/1 replica ready.

The development self-healing experiment did not affect production.

## Outcome

Successfully verified Argo CD self-healing in the local Kind development cluster.

When the actual Kubernetes state differed from the Git-defined desired state, Argo CD automatically restored the desired replica count.

This demonstrates GitOps reconciliation and self-healing functionality.
