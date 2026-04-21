# Upgrade Guide

## Общий принцип

Обновления `Kubernetes` нужно выполнять поэтапно и только после backup manifests и проверки совместимости версий.

## Перед обновлением

1. Зафиксировать текущую версию:

```bash
kubeadm version
kubectl version --client
kubelet --version
```

2. Снять backup:

```bash
./scripts/backup-manifests.sh
```

3. Проверить release notes целевой версии.
4. Проверить состояние кластера и отсутствие деградировавших pod'ов.

## Общая последовательность

1. Обновить пакет `kubeadm`.
2. Выполнить `kubeadm upgrade plan`.
3. Выполнить `kubeadm upgrade apply <target-version>`.
4. Обновить `kubelet` и `kubectl`.
5. Перезапустить `kubelet`.
6. Проверить состояние узла и системных pod'ов.

## После обновления

- проверить `kubectl get nodes`;
- проверить `kubectl get pods -A`;
- проверить ingress и прикладные сервисы;
- выполнить smoke-check через `scripts/health-check.sh`.

## Замечание

Для single-node кластера любое обновление затрагивает сразу и control-plane, и workload'ы, поэтому лучше выполнять его в согласованное окно обслуживания.
