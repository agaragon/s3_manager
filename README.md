# S3 Management - AWS S3 Mirror Application

Uma aplicação Ruby on Rails que funciona como um "espelho" do Amazon S3, permitindo que usuários visualizem, gerenciem e manipulem arquivos de buckets S3 através de uma interface web intuitiva.

## 📋 Funcionalidades

- **Autenticação AWS**: Login com credenciais AWS (Access Key ID e Secret Access Key)
- **Gerenciamento de Buckets**: Listagem e seleção de buckets S3
- **Navegação de Arquivos**: Interface estilo "explorer" para navegar pelos arquivos usando prefixos S3
- **Upload de Arquivos**: Upload de arquivos para o S3 através da aplicação
- **Download de Arquivos**: Download direto de arquivos do S3
- **Delete de Arquivos**: Exclusão de arquivos do S3
- **Breadcrumb Navigation**: Navegação hierárquica através de "pastas" (prefixos)

## 🔧 Requisitos

- Ruby 3.2.0
- Rails 7.1.6
- PostgreSQL 9.3 ou superior
- AWS Account com credenciais de acesso ao S3

## 🚀 Instalação

### 1. Clone o repositório

```bash
git clone <repository-url>
cd s3_management
```

### 2. Instale as dependências

```bash
bundle install
```

### 3. Configure o banco de dados

Crie e configure o banco de dados PostgreSQL:

```bash
# Crie o banco de dados
bin/rails db:create

# Execute as migrações (se houver)
bin/rails db:migrate
```

**Nota**: Esta aplicação não requer modelos do banco de dados para funcionar, pois armazena credenciais na sessão. O PostgreSQL é necessário apenas para o funcionamento básico do Rails.

### 4. Configure as variáveis de ambiente (opcional)

Para desenvolvimento, você pode configurar variáveis de ambiente no arquivo `.env` ou diretamente no sistema:

```bash
# .env (opcional)
DATABASE_URL=postgresql://usuario:senha@localhost/s3_management_development
```

## 🐳 Docker

### Usando Docker Compose (Recomendado)

A forma mais fácil de rodar a aplicação é usando Docker Compose, que configura automaticamente o PostgreSQL e a aplicação Rails:

1. **Construa e inicie os containers**:

```bash
docker-compose up --build
```

2. **Acesse a aplicação**:

Abra seu navegador e acesse:

```
http://localhost:3000
```

3. **Parar os containers**:

```bash
docker-compose down
```

4. **Ver logs**:

```bash
docker-compose logs -f
```

**Nota**: O Docker Compose cria automaticamente:
- Container PostgreSQL na porta 5432
- Container Rails na porta 3000
- Volumes persistentes para dados do PostgreSQL e cache de gems

### Usando apenas o Dockerfile do PostgreSQL

Se você quiser rodar apenas o PostgreSQL usando Docker:

1. **Construa a imagem**:

```bash
docker build -f Dockerfile.postgres -t s3_management_postgres .
```

2. **Execute o container**:

```bash
docker run -d \
  --name s3_management_db \
  -e POSTGRES_USER=s3_management \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=s3_management_development \
  -p 5432:5432 \
  s3_management_postgres
```

3. **Conecte a aplicação Rails local ao PostgreSQL**:

Configure a `DATABASE_URL` no seu ambiente ou `config/database.yml`:

```yaml
development:
  <<: *default
  database: s3_management_development
  username: s3_management
  password: postgres
  host: localhost
  port: 5432
```

## 🏃 Como Rodar

### Modo Desenvolvimento

1. **Inicie o servidor Rails**:

```bash
bin/rails server
```

ou

```bash
bin/rails s
```

2. **Acesse a aplicação**:

Abra seu navegador e acesse:

```
http://localhost:3000
```

### Modo Produção

Para produção, configure as variáveis de ambiente apropriadas e use um servidor de produção como Puma:

```bash
RAILS_ENV=production bin/rails server
```

## 📖 Como Usar

### 1. Autenticação AWS

1. Acesse a página inicial da aplicação
2. Insira suas credenciais AWS:
   - **Access Key ID**: Sua chave de acesso AWS
   - **Secret Access Key**: Sua chave secreta AWS
   - **Region**: Região AWS (padrão: `us-east-1`)
3. Clique em "Authenticate"

**Importante**: As credenciais são armazenadas apenas na sessão do navegador e não são persistidas no servidor.

### 2. Selecionar um Bucket

1. Após a autenticação, você verá uma lista de seus buckets S3
2. Clique no bucket desejado para acessar seus arquivos

### 3. Navegar pelos Arquivos

- Use o **breadcrumb** no topo para navegar entre pastas
- Clique em uma **pasta** (ícone 📁) para entrar nela
- Visualize **arquivos** com seus tamanhos e datas de modificação

### 4. Upload de Arquivos

1. Na pasta onde deseja fazer upload, use o formulário no topo
2. Selecione o arquivo desejado
3. Clique em "Upload File"
4. O arquivo será enviado para o S3 na localização atual

### 5. Download de Arquivos

1. Clique no botão **"Download"** ao lado do arquivo desejado
2. O arquivo será baixado para seu computador

### 6. Deletar Arquivos

1. Clique no botão **"Delete"** ao lado do arquivo desejado
2. Confirme a exclusão
3. O arquivo será removido do S3

### 7. Logout

1. Clique no botão **"Logout"** no topo da página
2. Suas credenciais AWS serão removidas da sessão

## 🛠️ Tecnologias Utilizadas

- **Ruby on Rails 7.1.6**: Framework web
- **AWS SDK for Ruby (aws-sdk-s3)**: Integração com Amazon S3
- **PostgreSQL**: Banco de dados
- **Puma**: Servidor web
- **Turbo Rails**: Aceleração de páginas
- **Stimulus**: Framework JavaScript minimalista

## 📁 Estrutura do Projeto

```
s3_management/
├── app/
│   ├── controllers/
│   │   ├── auth_controller.rb        # Autenticação AWS
│   │   ├── buckets_controller.rb     # Gerenciamento de buckets
│   │   └── files_controller.rb       # Gerenciamento de arquivos
│   ├── services/
│   │   └── s3_service.rb             # Service para operações S3
│   ├── helpers/
│   │   └── s3_helper.rb              # Helpers para formatação
│   └── views/
│       ├── auth/                     # Views de autenticação
│       ├── buckets/                  # Views de buckets
│       └── files/                    # Views de arquivos
├── config/
│   ├── routes.rb                     # Rotas da aplicação
│   └── initializers/
│       └── filter_parameter_logging.rb  # Filtro de segurança
└── Gemfile                           # Dependências Ruby
```

## 🔐 Segurança

- **Credenciais AWS**: Armazenadas apenas na sessão do usuário (não persistidas)
- **Filtro de Logs**: Credenciais sensíveis são filtradas dos logs do Rails
- **Path Traversal Protection**: Prevenção contra ataques de path traversal nos prefixos
- **Validação de Credenciais**: Validação de credenciais antes de operações

## 🧪 Testes

Para executar os testes (quando implementados):

```bash
bin/rails test
```

## 📝 Notas de Desenvolvimento

- Esta aplicação não modifica arquivos existentes, apenas permite upload, download e delete
- A navegação de "pastas" é baseada em prefixos S3 (o S3 não tem estrutura de pastas real)
- Upload de arquivos grandes pode levar algum tempo dependendo da conexão

## 🤝 Contribuindo

1. Faça um fork do projeto
2. Crie uma branch para sua feature (`git checkout -b feature/AmazingFeature`)
3. Commit suas mudanças (`git commit -m 'Add some AmazingFeature'`)
4. Push para a branch (`git push origin feature/AmazingFeature`)
5. Abra um Pull Request

## 📄 Licença

Este projeto é de código aberto e está disponível sob a licença MIT.
