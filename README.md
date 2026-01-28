# TP Images Minimales : Scratch & Distroless

## Objectif

Comprendre et créer des images Docker minimales pour réduire la surface d'attaque.

## Pré-requis

- **Docker** uniquement
- Pas besoin de Go, Rust, Node.js, Java, PHP, Python ou Haskell installés localement
- Tout se compile dans des containers Docker (multi-stage builds)

## Structure du projet

```
tp-scratch-distroless/
├── main.go                       # Serveur Go
├── src/main.rs                   # Serveur Rust
├── Cargo.toml                    # Config Rust
├── server.js                     # Serveur Node.js
├── Server.java                   # Serveur Java
├── server.php                    # Serveur PHP
├── server.py                     # Serveur Python
├── Server.hs                     # Serveur Haskell
├── package.json                  # Config Node.js
├── Dockerfile.scratch            # Go → scratch (0 CVE!)
├── Dockerfile.rust-scratch       # Rust → scratch (0 CVE!)
├── Dockerfile.rust-alpine        # Rust → alpine
├── Dockerfile.distroless         # Node → distroless
├── Dockerfile.alpine             # Node → alpine
├── Dockerfile.java-distroless    # Java → distroless
├── Dockerfile.java-alpine        # Java → alpine
├── Dockerfile.php-alpine         # PHP → alpine
├── Dockerfile.php-debian         # PHP → debian
├── Dockerfile.python-distroless  # Python → distroless
├── Dockerfile.python-alpine      # Python → alpine
├── Dockerfile.haskell-scratch    # Haskell → scratch (0 CVE!)
├── Dockerfile.haskell-alpine     # Haskell → alpine
├── build-all.sh                  # Script de build
└── README.md
```

---

## Démarrage rapide

```bash
# Construire TOUTES les images (Go, Rust, Node, Java, PHP, Python, Haskell)
./build-all.sh
```

---

## Comparaison des tailles (attendues)

| Image | Base | Taille | CVE typ. | Shell |
|-------|------|--------|----------|-------|
| app:scratch | scratch | ~6 MB | **0** | Non |
| app:rust-scratch | scratch | ~3 MB | **0** | Non |
| app:rust-alpine | rust:alpine | ~800 MB | 10-20 | Oui |
| app:distroless | distroless/nodejs | ~120 MB | 0-2 | Non |
| app:node-alpine | node:alpine | ~180 MB | 5-10 | Oui |
| app:java-distroless | distroless/java | ~220 MB | 0-2 | Non |
| app:java-alpine | temurin:alpine | ~340 MB | 5-15 | Oui |
| app:php-alpine | php:alpine | ~80 MB | 5-10 | Oui |
| app:php-debian | php:cli | ~500 MB | 20-50 | Oui |
| app:python-distroless | distroless/python | ~50 MB | 0-2 | Non |
| app:python-alpine | python:alpine | ~50 MB | 5-10 | Oui |
| app:haskell-scratch | scratch | ~15 MB | **0** | Non |
| app:haskell-alpine | haskell:slim | ~1 GB | 20-50 | Oui |

---

## Partie 1 : Go (scratch)

### Build
```bash
docker build -f Dockerfile.scratch -t app:scratch .
```

### Test
```bash
docker run -d -p 8080:8080 --name test-go app:scratch
curl http://localhost:8080
curl http://localhost:8080/health
curl http://localhost:8080/info
docker stop test-go && docker rm test-go
```

### Scan Trivy
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:scratch
# Attendu: 0 CVE !
```

---

## Partie 2 : Rust (scratch vs alpine)

> **Note:** Rust compile aussi en binaire statique comme Go !
> Image scratch possible avec **0 CVE** et binaire encore plus petit (~3 MB).

### Build
```bash
docker build -f Dockerfile.rust-scratch -t app:rust-scratch .
docker build -f Dockerfile.rust-alpine -t app:rust-alpine .
```

### Test
```bash
# Scratch (binaire statique musl)
docker run -d -p 8090:8080 --name test-rust app:rust-scratch
curl http://localhost:8090
curl http://localhost:8090/info
docker stop test-rust && docker rm test-rust

# Alpine (avec toolchain Rust)
docker run -d -p 8091:8080 --name test-rust-alpine app:rust-alpine
curl http://localhost:8091
docker stop test-rust-alpine && docker rm test-rust-alpine
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:rust-scratch
# Attendu: 0 CVE !

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:rust-alpine
```

---

## Partie 3 : Node.js (distroless vs alpine)

### Build
```bash
docker build -f Dockerfile.distroless -t app:distroless .
docker build -f Dockerfile.alpine -t app:node-alpine .
```

### Test
```bash
# Distroless
docker run -d -p 3000:3000 --name test-node app:distroless
curl http://localhost:3000
docker stop test-node && docker rm test-node

# Alpine
docker run -d -p 3001:3000 --name test-node-alpine app:node-alpine
curl http://localhost:3001
docker stop test-node-alpine && docker rm test-node-alpine
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:distroless

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:node-alpine
```

---

## Partie 4 : Java (distroless vs alpine)

### Build
```bash
docker build -f Dockerfile.java-distroless -t app:java-distroless .
docker build -f Dockerfile.java-alpine -t app:java-alpine .
```

### Test
```bash
# Distroless
docker run -d -p 8081:8080 --name test-java app:java-distroless
curl http://localhost:8081
curl http://localhost:8081/info
docker stop test-java && docker rm test-java

# Alpine
docker run -d -p 8082:8080 --name test-java-alpine app:java-alpine
curl http://localhost:8082
docker stop test-java-alpine && docker rm test-java-alpine
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:java-distroless

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:java-alpine
```

---

## Partie 5 : PHP (alpine vs debian)

> **Note:** Il n'existe pas d'image distroless officielle pour PHP.
> On compare donc Alpine (petit) vs Debian (gros).

### Build
```bash
docker build -f Dockerfile.php-alpine -t app:php-alpine .
docker build -f Dockerfile.php-debian -t app:php-debian .
```

### Test
```bash
# Alpine
docker run -d -p 8083:8080 --name test-php app:php-alpine
curl http://localhost:8083
curl http://localhost:8083/info
docker stop test-php && docker rm test-php

# Debian
docker run -d -p 8084:8080 --name test-php-debian app:php-debian
curl http://localhost:8084
docker stop test-php-debian && docker rm test-php-debian
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:php-alpine

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:php-debian
```

---

## Partie 6 : Python (distroless vs alpine)

### Build
```bash
docker build -f Dockerfile.python-distroless -t app:python-distroless .
docker build -f Dockerfile.python-alpine -t app:python-alpine .
```

### Test
```bash
# Distroless
docker run -d -p 8085:8080 --name test-python app:python-distroless
curl http://localhost:8085
curl http://localhost:8085/info
docker stop test-python && docker rm test-python

# Alpine
docker run -d -p 8086:8080 --name test-python-alpine app:python-alpine
curl http://localhost:8086
docker stop test-python-alpine && docker rm test-python-alpine
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:python-distroless

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:python-alpine
```

---

## Partie 7 : Haskell (scratch vs alpine)

> **Note:** Haskell peut compiler en binaire statique comme Go/Rust !
> L'image scratch est donc possible avec 0 CVE.

### Build
```bash
docker build -f Dockerfile.haskell-scratch -t app:haskell-scratch .
docker build -f Dockerfile.haskell-alpine -t app:haskell-alpine .
```

### Test
```bash
# Scratch (binaire statique)
docker run -d -p 8087:8080 --name test-haskell app:haskell-scratch
curl http://localhost:8087
curl http://localhost:8087/info
docker stop test-haskell && docker rm test-haskell

# Alpine (avec runtime GHC)
docker run -d -p 8088:8080 --name test-haskell-alpine app:haskell-alpine
curl http://localhost:8088
docker stop test-haskell-alpine && docker rm test-haskell-alpine
```

### Scan comparatif
```bash
docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:haskell-scratch

docker run --rm -v /var/run/docker.sock:/var/run/docker.sock \
  aquasec/trivy image app:haskell-alpine
```

---

## Tableau comparatif à remplir

| Langage | Image | Taille | CVE Total | CVE Critical | Shell |
|---------|-------|--------|-----------|--------------|-------|
| Go | scratch | ___ MB | ___ | ___ | Non |
| Rust | scratch | ___ MB | ___ | ___ | Non |
| Rust | alpine | ___ MB | ___ | ___ | Oui |
| Node | distroless | ___ MB | ___ | ___ | Non |
| Node | alpine | ___ MB | ___ | ___ | Oui |
| Java | distroless | ___ MB | ___ | ___ | Non |
| Java | alpine | ___ MB | ___ | ___ | Oui |
| PHP | alpine | ___ MB | ___ | ___ | Oui |
| PHP | debian | ___ MB | ___ | ___ | Oui |
| Python | distroless | ___ MB | ___ | ___ | Non |
| Python | alpine | ___ MB | ___ | ___ | Oui |
| Haskell | scratch | ___ MB | ___ | ___ | Non |
| Haskell | alpine | ___ MB | ___ | ___ | Oui |

---

## Test de l'absence de shell

```bash
# Ces commandes doivent ÉCHOUER (pas de shell)
docker run -it app:scratch /bin/sh
docker run -it app:rust-scratch /bin/sh
docker run -it app:distroless /bin/sh
docker run -it app:java-distroless /bin/sh
docker run -it app:python-distroless /bin/sh
docker run -it app:haskell-scratch /bin/sh

# Ces commandes fonctionnent (shell disponible)
docker run -it app:rust-alpine /bin/sh
docker run -it app:node-alpine /bin/sh
docker run -it app:java-alpine /bin/sh
docker run -it app:php-alpine /bin/sh
docker run -it app:python-alpine /bin/sh
docker run -it app:haskell-alpine /bin/sh
```

---

## Points clés

| Langage | Image minimale | Commentaire |
|---------|----------------|-------------|
| Go | `scratch` | Binaire statique, 0 CVE |
| Rust | `scratch` | Binaire statique, 0 CVE |
| Haskell | `scratch` | Binaire statique, 0 CVE |
| Node.js | `distroless/nodejs` | Runtime minimal |
| Java | `distroless/java` | JRE minimal |
| Python | `distroless/python` | Runtime minimal |
| PHP | `php:alpine` | Pas de distroless officiel |

### Règle d'or

> **Moins de composants = Moins de surface d'attaque = Moins de CVE**

---

## Nettoyage

```bash
# Supprimer tous les containers de test
docker rm -f test-go test-rust test-rust-alpine \
  test-node test-node-alpine test-java test-java-alpine \
  test-php test-php-debian test-python test-python-alpine \
  test-haskell test-haskell-alpine 2>/dev/null

# Supprimer toutes les images du TP
docker rmi app:scratch app:rust-scratch app:rust-alpine \
  app:distroless app:node-alpine \
  app:java-distroless app:java-alpine \
  app:php-alpine app:php-debian \
  app:python-distroless app:python-alpine \
  app:haskell-scratch app:haskell-alpine 2>/dev/null

# Nettoyage général
docker system prune -f
```

---

## Ressources

- [Distroless GitHub](https://github.com/GoogleContainerTools/distroless)
- [Chainguard Images](https://www.chainguard.dev/chainguard-images)
- [Docker Multi-stage Builds](https://docs.docker.com/build/building/multi-stage/)
