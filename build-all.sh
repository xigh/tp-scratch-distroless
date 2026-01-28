#!/bin/bash
# build-all.sh - Construit toutes les images Docker du TP
# Pre-requis: Docker uniquement (pas besoin de Go, Rust, Node.js, Java, PHP, Python ou Haskell)

set -e

echo "========================================"
echo "  TP Images Minimales - Build"
echo "========================================"
echo ""

# Couleurs
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# =============================================================================
# GO
# =============================================================================
echo -e "${YELLOW}=== GO ===${NC}"

echo -e "${BLUE}[Go 1/1] Construction app:scratch (Go)...${NC}"
docker build -f Dockerfile.scratch -t app:scratch .
echo -e "${GREEN}✓ app:scratch construite${NC}"
echo ""

# =============================================================================
# RUST
# =============================================================================
echo -e "${YELLOW}=== RUST ===${NC}"

echo -e "${BLUE}[Rust 1/2] Construction app:rust-scratch...${NC}"
docker build -f Dockerfile.rust-scratch -t app:rust-scratch .
echo -e "${GREEN}✓ app:rust-scratch construite${NC}"

echo -e "${BLUE}[Rust 2/2] Construction app:rust-alpine...${NC}"
docker build -f Dockerfile.rust-alpine -t app:rust-alpine .
echo -e "${GREEN}✓ app:rust-alpine construite${NC}"
echo ""

# =============================================================================
# NODE.JS
# =============================================================================
echo -e "${YELLOW}=== NODE.JS ===${NC}"

echo -e "${BLUE}[Node 1/2] Construction app:distroless (Node.js)...${NC}"
docker build -f Dockerfile.distroless -t app:distroless .
echo -e "${GREEN}✓ app:distroless construite${NC}"

echo -e "${BLUE}[Node 2/2] Construction app:node-alpine (Node.js)...${NC}"
docker build -f Dockerfile.alpine -t app:node-alpine .
echo -e "${GREEN}✓ app:node-alpine construite${NC}"
echo ""

# =============================================================================
# JAVA
# =============================================================================
echo -e "${YELLOW}=== JAVA ===${NC}"

echo -e "${BLUE}[Java 1/2] Construction app:java-distroless...${NC}"
docker build -f Dockerfile.java-distroless -t app:java-distroless .
echo -e "${GREEN}✓ app:java-distroless construite${NC}"

echo -e "${BLUE}[Java 2/2] Construction app:java-alpine...${NC}"
docker build -f Dockerfile.java-alpine -t app:java-alpine .
echo -e "${GREEN}✓ app:java-alpine construite${NC}"
echo ""

# =============================================================================
# PHP
# =============================================================================
echo -e "${YELLOW}=== PHP ===${NC}"

echo -e "${BLUE}[PHP 1/2] Construction app:php-alpine...${NC}"
docker build -f Dockerfile.php-alpine -t app:php-alpine .
echo -e "${GREEN}✓ app:php-alpine construite${NC}"

echo -e "${BLUE}[PHP 2/2] Construction app:php-debian...${NC}"
docker build -f Dockerfile.php-debian -t app:php-debian .
echo -e "${GREEN}✓ app:php-debian construite${NC}"
echo ""

# =============================================================================
# PYTHON
# =============================================================================
echo -e "${YELLOW}=== PYTHON ===${NC}"

echo -e "${BLUE}[Python 1/2] Construction app:python-distroless...${NC}"
docker build -f Dockerfile.python-distroless -t app:python-distroless .
echo -e "${GREEN}✓ app:python-distroless construite${NC}"

echo -e "${BLUE}[Python 2/2] Construction app:python-alpine...${NC}"
docker build -f Dockerfile.python-alpine -t app:python-alpine .
echo -e "${GREEN}✓ app:python-alpine construite${NC}"
echo ""

# =============================================================================
# HASKELL
# =============================================================================
echo -e "${YELLOW}=== HASKELL ===${NC}"

echo -e "${BLUE}[Haskell 1/2] Construction app:haskell-scratch...${NC}"
docker build -f Dockerfile.haskell-scratch -t app:haskell-scratch .
echo -e "${GREEN}✓ app:haskell-scratch construite${NC}"

echo -e "${BLUE}[Haskell 2/2] Construction app:haskell-alpine...${NC}"
docker build -f Dockerfile.haskell-alpine -t app:haskell-alpine .
echo -e "${GREEN}✓ app:haskell-alpine construite${NC}"
echo ""

# =============================================================================
# RESULTATS
# =============================================================================
echo "========================================"
echo "  Comparaison des tailles"
echo "========================================"
echo ""
echo "REPOSITORY          TAG              SIZE"
echo "-------------------------------------------"
docker images --format "{{.Repository}}\t{{.Tag}}\t{{.Size}}" | grep "^app:" | sort
echo ""

echo "========================================"
echo "  Ports par defaut"
echo "========================================"
echo ""
echo "  Go (scratch)         : 8080"
echo "  Rust (scratch)       : 8080"
echo "  Rust (alpine)        : 8080"
echo "  Node (distroless)    : 3000"
echo "  Node (alpine)        : 3000"
echo "  Java (distroless)    : 8080"
echo "  Java (alpine)        : 8080"
echo "  PHP (alpine)         : 8080"
echo "  PHP (debian)         : 8080"
echo "  Python (distroless)  : 8080"
echo "  Python (alpine)      : 8080"
echo "  Haskell (scratch)    : 8080"
echo "  Haskell (alpine)     : 8080"
echo ""

echo "========================================"
echo "  Commandes de test"
echo "========================================"
echo ""
echo "# Go"
echo "docker run -d -p 8080:8080 --name test-go app:scratch"
echo "curl http://localhost:8080"
echo ""
echo "# Rust"
echo "docker run -d -p 8090:8080 --name test-rust app:rust-scratch"
echo "curl http://localhost:8090"
echo ""
echo "# Node"
echo "docker run -d -p 3000:3000 --name test-node app:distroless"
echo "curl http://localhost:3000"
echo ""
echo "# Java"
echo "docker run -d -p 8081:8080 --name test-java app:java-distroless"
echo "curl http://localhost:8081"
echo ""
echo "# PHP"
echo "docker run -d -p 8082:8080 --name test-php app:php-alpine"
echo "curl http://localhost:8082"
echo ""
echo "# Python"
echo "docker run -d -p 8083:8080 --name test-python app:python-distroless"
echo "curl http://localhost:8083"
echo ""
echo "# Haskell"
echo "docker run -d -p 8084:8080 --name test-haskell app:haskell-scratch"
echo "curl http://localhost:8084"
echo ""
