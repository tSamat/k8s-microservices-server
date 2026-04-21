# Metrics Server Notes

`metrics-server` обычно удобнее ставить из официального manifest или через `Helm`.

После установки нужно проверить:

```bash
kubectl top nodes
kubectl top pods -A
```

Если метрики не появляются, проверить:
- доступность kubelet summary API;
- сертификаты kubelet;
- параметры запуска `metrics-server`.
