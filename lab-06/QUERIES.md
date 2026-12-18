# Queries

Run in https://grizik.tech/obs/vmui/ on 18 Dec 2026, about 19:38 UTC, after some traffic and a few `/boom` calls (500 on purpose). Every query sums over `copy`: each copy counts only its own requests.

## 1. Error rate by environment

```promql
sum by (env) (rate(app_errors_total{student="Daria-Korotych"}[5m]))
  / sum by (env) (rate(app_requests_total{student="Daria-Korotych"}[5m]))
```

```
integration  0.0127   (1.3% of requests were 5xx)
prod         0.0169   (1.7%)
```

All of these errors are my `/boom` calls. A mistyped URL is a 404 and does not count.

## 2. p95 latency from the histogram

```promql
histogram_quantile(0.95,
  sum by (le, env) (rate(app_request_seconds_bucket{student="Daria-Korotych"}[5m])))
```

```
integration  0.0389 s  (39 ms)
prod         0.0019 s  (1.9 ms)
```

## 3. My question: which route makes integration slower?

```promql
histogram_quantile(0.95,
  sum by (le, env, route) (rate(app_request_seconds_bucket{student="Daria-Korotych"}[5m])))
```

```
integration  /visits  0.0498 s
integration  /cats    0.0019 s
integration  /boom    0.0019 s
prod         /cats    0.0019 s
prod         /boom    0.0019 s
```

Only integration got `/visits` traffic, and `/visits` writes to Postgres. That one route is the whole difference in p95. Prod is not "faster": it just was not asked to do the slow thing.
