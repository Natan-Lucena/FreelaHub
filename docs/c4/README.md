# Diagramas C4 do FreelaHub

Todos os diagramas do projeto, do nível mais geral ao mais detalhado. A fonte única é o arquivo [`workspace.dsl`](workspace.dsl), e todas as imagens desta página são exportadas dele. Para navegar nos diagramas, cole o conteúdo em [playground.structurizr.com](https://playground.structurizr.com) ou rode o Structurizr local (veja o README principal) e escolha a visão no menu.

| Nível | Visões |
|---|---|
| 1. Contexto | `Contexto` |
| 2. Containers | `Containers` |
| 3. Componentes | `ComponentesWeb`, `RF01_Componentes`, `RF02_Componentes`, `RF04_Componentes`, `RF05_Componentes` e `RF06_Componentes` |
| 4. Código | `Codigo_Geral` e um exemplo detalhado: `RF05_Codigo` |

O nível 4 é opcional no C4 e serve para as partes mais críticas. Por isso há uma visão geral e um único exemplo detalhado: o aceite de proposta (RF05), que altera proposta, projeto e contrato em uma única transação.

Regras seguidas no modelo:
- Cada container é declarado dentro do sistema FreelaHub e cada componente dentro do seu container, para aparecerem dentro da caixa (boundary) correta.
- Todo elemento tem nome, tipo ou tecnologia e descrição.
- Todo relacionamento tem descrição e tecnologia, e cada visão tem título, descrição e legenda.

## Legenda

| Elemento | Representação |
|---|---|
| Pessoa | Azul-escuro, em formato de pessoa |
| Sistema FreelaHub | Azul |
| Sistema externo | Cinza-escuro |
| Container | Azul médio (o banco de dados é um cilindro e a Aplicação Web, uma janela de navegador) |
| Componente da Aplicação Web | Azul-claro |
| Adaptador de entrada | Azul bem claro |
| Caso de uso (aplicação) | Azul, dentro da API Backend |
| Porta | Amarelo, com cantos arredondados |
| Domínio | Verde |
| Adaptador de saída | Cinza-claro |

As setas vão de quem usa para quem é usado. O texto entre colchetes informa o tipo e a tecnologia. Cada imagem traz a sua legenda logo abaixo do diagrama.

## Nível 1: Contexto

### Contexto

![Contexto](contexto.png)

## Nível 2: Containers

### Containers

![Containers](containers.png)

## Nível 3: Componentes

### Aplicação Web

![Aplicação Web](componentes-web.png)

### RF01: Cadastro e autenticação

![RF01: Cadastro e autenticação](componentes-rf01.png)

### RF02 e RF03: Projetos

![RF02 e RF03: Projetos](componentes-rf02.png)

### RF04 e RF07: Propostas e notificações

![RF04 e RF07: Propostas e notificações](componentes-propostas.png)

### RF05: Aceite de proposta

![RF05: Aceite de proposta](componentes-rf05.png)

### RF06: Pagamento

![RF06: Pagamento](componentes-rf06.png)

## Nível 4: Código

### Visão geral da API Backend

Reúne o domínio, as portas e os adaptadores de saída de todas as fatias (visão `Codigo_Geral`). Os casos de uso aparecem nos diagramas de Componentes. Ficam de fora o `SeedAdministrador`, os adaptadores em memória usados nos testes e os erros de domínio.

![Visão geral do código da API Backend](codigo/geral.png)

### Exemplo detalhado: RF05, aceite de proposta

Visão `RF05_Codigo`: o caso de uso `AceitarProposta`, as portas que ele usa, os adaptadores PostgreSQL e as classes de domínio `Contrato` e `Proposta`.

![RF05: Aceite de proposta](codigo/aceite-de-proposta.png)
