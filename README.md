# Challenge DevOps

## Visão Geral

Este projeto implementa uma solução completa de DevOps, integrando uma aplicação Node.js com orquestração via Kubernetes e IaC através do Terraform. O projeto demonstra as melhores práticas de containerização, deploy em cluster Kubernetes e automação através de pipeline CI/CD com GitHub Actions.

A aplicação é uma API REST simples desenvolvida com Express.js que expõe um endpoint de health check, servindo como base para apresentar todo o ciclo de vida de uma aplicação em ambiente cloud-native.

---

## Arquitetura

A arquitetura segue o padrão cloud-native com componentes distribuídos.

**Fluxo de Requisição:**
1. Cliente realiza requisição HTTP
2. Ingress roteia o tráfego
3. Service distribui entre os Pods (NodePort na porta 80 e Pod 8080)
4. Pods executam a aplicação Node.js
5. Endpoint `/health` retorna status da aplicação

---

## Tecnologias Utilizadas

### **Node.js**
Framework Server-side utilizado para desenvolver a aplicação. Versão 20 (Alpine) para menor tamanho de imagem Docker.

### **Express.js**
Framework web minimalista para Node.js. Implementa o servidor HTTP e define rotas da API REST, incluindo o endpoint de health check.

### **Docker**
Containerização da aplicação para garantir consistência entre ambientes. A imagem é baseada em `node:20-alpine` para otimização de tamanho e segurança.

### **Kubernetes (K8s)**
Orquestração de containers em produção. Gerencia:
- **Deployment**: Define 2 replicas da aplicação com probes de liveness e readiness
- **Service**: Expõe a aplicação internamente (NodePort)
- **Ingress**: Roteia tráfego externo para a aplicação

### **Terraform**
Infrastructure as Code que gerencia os manifests Kubernetes. Utiliza o provider `local` para exportar e versionar os arquivos YAML de Kubernetes.

### **GitHub Actions**
Pipeline CI/CD automatizado que:
- Realiza build da imagem Docker
- Executa auditorias de dependências com npm audit
- Escaneia vulnerabilidades com Trivy

---

### **Descrição das Pastas**

#### /app
Contém toda a aplicação Node.js com Express. Inclui:
- server.js: Servidor principal com rota GET `/health`
- package.json: Dependências (Express ^5.2.1)
- node_modules/: Dependências instaladas (`npm install`)
- .gitignore: Exclui node_modules, package-lock.json e .env do versionamento

#### /k8s
Manifests Kubernetes em YAML:
- Deployment com 2 replicas, probes de saúde e resource limits
- Service do tipo NodePort expondo a porta 80
- Ingress para roteamento de tráfego HTTP

#### /terraform
Configuração Infrastructure as Code:
- Provider local para gerenciar manifests K8s
- Variáveis para ambiente (dev/production)
- Outputs exportando o ambiente configurado

#### /.github/workflows
Pipeline CI/CD com GitHub Actions:
- Executa build da imagem Docker
- Valida dependências e busca vulnerabilidades
- Escaneia vulnerabilidades da imagem com Trivy

---

## Como Executar o Projeto Localmente

### **Pré-requisitos**

- Node.js 20+ instalado
- npm (gerenciador de pacotes)
- (Opcional) curl para testar endpoints

### **Instalação e Execução**

1. **Navegar até a pasta da aplicação:**
```bash
cd app
```

2. **Instalar dependências:**
```bash
npm install
```

3. **Iniciar a aplicação:**
```bash
npm start
```

A aplicação iniciará na porta 8080:
```
Servidor funcionando na porta 8080
```

4. **Testar o endpoint de health:**
```bash
curl http://localhost:8080/health
```

**Resposta esperada:**
```json
{
  "status": "Ok",
  "mensagem": "Servidor rodando",
  "ambiente": "Teste"
}
```

5. **Parar a aplicação:**
Pressione `Ctrl + C` no terminal

---

## Docker

### **Build da Imagem**

Execute o build a partir da raiz do projeto:

```bash
docker build -t devops-app:latest .
```

**O que acontece:**
1. Utiliza Node 20 Alpine como base
2. Define diretório de trabalho `/app`
3. Copia `package*.json` da pasta `app/`
4. Instala dependências em modo produção
5. Copia código fonte
6. Cria usuário não-root `serviceUser` para segurança
7. Expõe porta 8080
8. Define comando para iniciar a aplicação

### **Executar Container**

```bash
docker run -p 8080:8080 devops-app:latest
```

**Acesso à aplicação:**
```bash
curl http://localhost:8080/health
```

### **Listar Imagens**

```bash
docker images | grep devops-app
```

---

## Kubernetes

### **Componentes Implantados**

#### **Deployment**
- Nome: 'devops-app'
- Replicas: 2
- Imagem: 'devops-app:latest'
- CPU: 100m (request) / 200m (limit)
- Memória: 128Mi (request) / 256Mi (limit)
- Probes: Liveness e Readiness no endpoint '/health'

#### **Service**
- Nome: 'devops-service'
- Tipo: NodePort
- Porta: 80 (externo) → 8080 (interno)
- EXTERNAL-IP: Nenhum (NodePort)

#### **Ingress**
- Nome: 'devops-ingress'
- Rota HTTP: '/' - 'devops-service:80'
- Path Type: Prefix

### **Aplicar Manifests**

```bash
kubectl apply -f k8s/
```

**Verificar deployment:**
```bash
kubectl get deployments
kubectl get pods
kubectl get svc
kubectl get ingress
```

### **Verificar Status dos Pods**

```bash
kubectl get pods
```

### **Acessar Logs**

```bash
kubectl logs -f deployment/devops-app
```

### **Testar Health Check**

```bash
kubectl port-forward svc/devops-service 8080:80
curl http://localhost:8080/health
```

---

## Pipeline CI/CD

### **Nome do Pipeline**
'Challenge Pipeline'

### **Disparador**
- Push na branch 'main'

### **Etapas de Execução**

#### **1. Checkout do Código**
```yaml
uses: actions/checkout@v3
```
Baixa o código do repositório para o runner.

#### **2. Build da Imagem Docker**
```bash
docker build -t devops-app ./App
```
Constrói a imagem Docker com tag `devops-app`.

#### **3. Verificação de Dependências**
```bash
cd ./App
npm install
npm audit --audit-level=high
```
- Instala dependências
- Executa auditoria de segurança
- Falha se houver vulnerabilidades críticas/altas

#### **4. Scan de Vulnerabilidade com Trivy**
```yaml
uses: aquasecurity/trivy-action@master
with:
  image-ref: devops-app
```
Escaneia a imagem Docker em busca de vulnerabilidades conhecidas usando Trivy.

### **Fluxo Completo**
```
Push em main - Checkout do código - Build Docker - npm audit - Trivy scan

---

## Terraform

### **Objetivo**
Gerenciar os manifests Kubernetes como código, permitindo versionamento e reutilização.

### **Provider Utilizado**
- **local**: Gerencia recursos locais (arquivos)

### **Recursos**

#### **1. local_file (k8s_deployment)**
```hcl
Lê: ../k8s/deployment.yaml
Escreve: ../k8s/tf-deployment.yaml
```

#### **2. local_file (k8s_service)**
```hcl
Lê: ../k8s/service.yaml
Escreve: ../k8s/tf-service.yaml
```

#### **3. local_file (k8s_ingress)**
```hcl
Lê: ../k8s/ingress.yaml
Escreve: ../k8s/tf-ingress.yaml
```

### **Comandos Terraform**

#### **Inicializar Terraform**
```bash
cd terraform
terraform init
```
Baixa providers e inicializa estado.

#### **Planejar Alterações**
```bash
terraform plan
```
Mostra as alterações que serão aplicadas.

#### **Aplicar Configuração**
```bash
terraform apply
```
Cria/atualiza os recursos (gera arquivos YAML).

#### **Destruir Recursos**
```bash
terraform destroy
```
Remove os recursos gerenciados pelo Terraform.

#### **Visualizar Estado**
```bash
terraform state list
terraform state show local_file.k8s_deployment
```

#### **Exportar Outputs**
```bash
terraform output
```
---

## Segurança

### **npm audit**
Realizado no pipeline CI/CD:
```bash
npm audit --audit-level=high
```

**Análise:**
- Verifica vulnerabilidades conhecidas nas dependências
- `--audit-level=high` falha se encontrar vulnerabilidades críticas ou altas
- O projeto utiliza apenas `express@^5.2.1`, dependência confiável

### **Trivy Scan**
Realizado no pipeline CI/CD:
```bash
trivy image devops-app
```

**Análise:**
- Escaneia a imagem Docker em busca de vulnerabilidades no OS, bibliotecas e aplicações
- Busca em databases públicas (NVD, etc)
- Fornece relatório detalhado de riscos

### **Segurança na Imagem Docker**
- Usuário não-root: `serviceUser` (evita container com privilégios root)
- Imagem Alpine: Menor superfície de ataque (base minimalista)
- Instalação apenas de dependências de produção: `npm install --production`

### **Kubernetes Pod Security**
- Resource limits: Previne consumo excessivo de recursos
- Health probes: Detecta e reinicia pods com falhas
- Service principal: Pod apenas pode ser acessado através do Service

---

## Possíveis Melhorias

### **1. Monitoramento e Observabilidade**
- Integrar Prometheus para métricas da aplicação
- Adicionar Grafana para visualização em tempo real
- Implementar ELK Stack (Elasticsearch, Logstash, Kibana) para logs centralizados

### **2. Deploy em Cloud**
- AWS: EKS (Elastic Kubernetes Service) com provider Terraform
- Google Cloud: GKE (Google Kubernetes Engine)
- Azure: AKS (Azure Kubernetes Service)
- Adicionar Terraform para provisionar infraestrutura cloud

### **3. Continuous Deployment**
- Substituir pipeline manual por CD automático (ArgoCD, Flux)
- Integrar GitOps para deploy automático ao merge em main
- Adicionar rollback automático em caso de falhas

### **4. Testes Automatizados**
- Testes unitários com Jest
- Testes de integração
- Cobertura de código com Codecov

### **5. Segurança Aprimorada**
- Implementar RBAC (Role-Based Access Control) no Kubernetes
- Usar Network Policies para limitar tráfego entre pods
- Integrar scanning de secrets (git-secrets, TruffleHog)
- Implementar HTTPS/TLS no Ingress

### **6. Performance e Escalabilidade**
- Implementar HPA (Horizontal Pod Autoscaler) baseado em CPU/memória
- Usar cache distribuído (Redis)
- Implementar API rate limiting
- Otimizar tamanho da imagem Docker (multi-stage build)

### **7. Backup e Disaster Recovery**
- Backup automático de estado Terraform
- Backup de dados no Kubernetes (Velero)
- Plano de recuperação de desastre

### **8. Documentação e DevOps**
- Adicionar Swagger/OpenAPI para documentar endpoints
- Implementar change management e aprovações
- Criar runbooks para operações comuns

### **9. Integração com Sistemas Externos**
- Envio de eventos para observabilidade (DataDog, New Relic)
- Integração com sistemas de ticket (Jira, ServiceNow)
- Webhooks para notificações (Slack, Teams)

---

## Referências

- [Express.js Documentation](https://expressjs.com/)
- [Node.js Official](https://nodejs.org/)
- [Docker Documentation](https://docs.docker.com/)
- [Kubernetes Official](https://kubernetes.io/docs/)
- [Terraform Documentation](https://www.terraform.io/docs/)
- [GitHub Actions Documentation](https://docs.github.com/en/actions)
- [Trivy Scanner](https://github.com/aquasecurity/trivy)

---

## Autor
Rodrigo Nakata

Desenvolvido como Challenge DevOps

