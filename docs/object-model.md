---
owner: Lucas Linnemann
last-reviewed: 2026-11-09
---

# Kubernetes object model

The objects the lab cluster uses, one line each, grouped by what they do.

## Carries traffic

- **Ingress**: a routing rule: requests for this host name and path go to this Service. It does nothing by itself; the ingress-nginx controller reads it and does the routing.
- **Service**: one stable name and address in front of a changing set of pods. It finds its pods by label, and other pods reach it by name (`hello`, or `postgres.db` from another namespace).

## Creates and manages

- **Deployment**: what you write for an app that holds no data: the pod template and how a change rolls out. It creates a new ReplicaSet for each version, which is what makes a rollout and an undo possible.
- **ReplicaSet**: keeps a set number of identical pods running. Delete a pod and it starts a replacement. Created by a Deployment, never written by hand.
- **StatefulSet**: the Deployment's counterpart for things that hold data. Each pod gets a fixed name (`postgres-0`) and its own disk claim, and comes back with both.

## Runs the work

- **Pod**: the smallest thing Kubernetes runs; one or more containers that share a network address and live and die together.

## Plugs into a pod

- **ConfigMap**: settings that are fine to read, kept outside the image. They arrive in the pod as environment variables.
- **Secret**: the same mechanism for values that must not be printed (passwords, keys). The value is only encoded, not encrypted; who can read it is controlled by roles.
- **ServiceAccount**: the identity a pod uses when it talks to the Kubernetes API.
- **Role**: a list of allowed actions on kinds of objects in one namespace (for example get, list and watch pods). It does nothing until a RoleBinding gives it to a ServiceAccount or a user.
- **PVC**: a request for disk. The pod mounts it; the data stays when the pod is deleted and the next pod picks it up.

## How they connect

- **A request:** laptop, Ingress, Service, Pod. The Deployment and ReplicaSet are never on that path.
- **Ownership:** Deployment creates ReplicaSet creates Pods. A StatefulSet creates its pods and their disk claims directly.
- **Rule of thumb:** apps that hold nothing scale out by adding pods; the database scales up, because every pod shares one copy of the data.