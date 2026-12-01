workspace "FreelaHub: Marketplace de Freelancers" "Modelo C4 do trabalho final de Arquitetura de Software (Tema 11)" {

    !identifiers hierarchical

    model {
        cliente = person "Cliente" "Pessoa ou empresa que publica projetos e contrata freelancers."
        freelancer = person "Freelancer" "Profissional que busca projetos e envia propostas."
        admin = person "Administrador" "Modera usuários, projetos e disputas."

        gatewayPagamento = softwareSystem "Gateway de Pagamento" "Processa pagamentos (ex.: Mercado Pago ou Stripe em modo sandbox)." "Externo"
        servicoEmail = softwareSystem "Serviço de E-mail" "Envia notificações por e-mail (ex.: SendGrid)." "Externo"

        freelahub = softwareSystem "FreelaHub" "Plataforma que conecta clientes a freelancers, gerenciando projetos, propostas, contratos e pagamentos." {
            webapp = container "Aplicação Web" "Interface para clientes, freelancers e administradores." "React + TypeScript" "Browser" {
                roteamento = component "Roteamento e Guardas" "Define as rotas e restringe o acesso por perfil." "React Router"
                sessao = component "Sessão" "Mantém o usuário logado e o token JWT." "React Context"
                paginasAutenticacao = component "Páginas de Autenticação" "Login e cadastro." "React"
                paginasProjetos = component "Páginas de Projetos" "Projetos abertos, detalhe, novo projeto e meus projetos." "React"
                paginasPropostas = component "Páginas de Propostas" "Envio de proposta e propostas recebidas." "React"
                paginasContratos = component "Páginas de Contratos" "Contratos, pagamento e confirmação de entrega." "React"
                paginaInicial = component "Página Inicial" "Apresenta a plataforma e leva ao login e ao cadastro." "React"
                clienteApi = component "Cliente da API" "Portas por recurso com adaptadores HTTP e simulado." "TypeScript + fetch"
            }
            api = container "API Backend" "Regras de negócio do marketplace, organizada em Arquitetura Hexagonal (domínio + portas + adaptadores)." "Node.js + Express + TypeScript" {
                # Fatia RF04 e RF07: propostas e notificações
                rotasPropostas = component "Rotas de Propostas" "POST e GET /projetos/{id}/propostas. Converte HTTP em chamadas aos casos de uso." "Express Router" "RF04,AdaptadorEntrada"
                enviarProposta = component "EnviarProposta" "Caso de uso: valida perfil, RN02 e RN03, cria a proposta PENDENTE e notifica o cliente." "TypeScript" "RF04,Aplicacao"
                listarPropostas = component "ListarPropostasDoProjeto" "Caso de uso: lista as propostas de um projeto para o cliente dono." "TypeScript" "RF04,Aplicacao"
                proposta = component "Proposta" "Entidade de domínio. Status: PENDENTE, ACEITA ou RECUSADA." "TypeScript" "RF04,Dominio"
                statusProposta = component "StatusProposta" "Enumeração: PENDENTE, ACEITA e RECUSADA." "Tipo TypeScript" "RF04,Dominio,SomenteCodigo"
                propostaRepository = component "PropostaRepository" "Porta de saída para persistência de propostas." "Interface TypeScript" "RF04,Porta"
                projetoConsulta = component "ProjetoConsulta" "Porta de saída de leitura do dono, título e status do projeto." "Interface TypeScript" "RF04,Porta"
                notificationService = component "NotificationService" "Porta de saída para notificações de eventos do fluxo." "Interface TypeScript" "RF04,Porta"
                postgresPropostaRepository = component "PostgresPropostaRepository" "Implementa PropostaRepository sobre a tabela propostas." "node-postgres" "RF04,AdaptadorSaida"
                consoleNotification = component "ConsoleNotificationAdapter" "Implementa NotificationService registrando destinatário, assunto e corpo no console." "TypeScript" "RF04,AdaptadorSaida"

                # Fatia RF05: aceite de proposta e contratos
                contratoController = component "ContratoController" "Recebe POST /propostas/{id}/aceite, GET /contratos, GET /contratos/{id} e as rotas de pagamento do RF06." "Express Router" "RF05,RF06,AdaptadorEntrada"
                aceitarProposta = component "AceitarProposta" "Caso de uso: aceita a proposta, recusa as demais, inicia o projeto e gera o contrato em uma transação." "TypeScript" "RF05,Aplicacao"
                consultarContratos = component "ConsultarContratos" "Caso de uso: lista e detalha contratos do usuário participante." "TypeScript" "RF05,Aplicacao"
                contrato = component "Contrato" "Entidade de domínio. Status: ATIVO ou CONCLUIDO." "TypeScript" "RF05,Dominio"
                contratoRepository = component "ContratoRepository" "Porta de saída para persistência de contratos." "Interface TypeScript" "RF05,Porta"
                unidadeDeTrabalho = component "UnidadeDeTrabalho" "Porta de saída para execução transacional." "Interface TypeScript" "RF05,Porta"
                projetoInicio = component "ProjetoInicio" "Porta de saída para a transição de ABERTO para EM_ANDAMENTO." "Interface TypeScript" "RF05,Porta"
                postgresContratoRepository = component "PostgresContratoRepository" "Implementa ContratoRepository com SQL." "node-postgres" "RF05,AdaptadorSaida"
                postgresUnidadeDeTrabalho = component "PostgresUnidadeDeTrabalho" "Implementa UnidadeDeTrabalho com transações do PostgreSQL." "node-postgres" "RF05,AdaptadorSaida"
                postgresProjetoInicio = component "PostgresProjetoInicio" "Implementa ProjetoInicio com atualização condicional." "node-postgres" "RF05,AdaptadorSaida"
                statusContrato = component "StatusContrato" "Enumeração: ATIVO e CONCLUIDO." "Tipo TypeScript" "RF05,Dominio,SomenteCodigo"
                contratoJaConcluidoError = component "ContratoJaConcluidoError" "Erro lançado ao concluir um contrato já concluído." "Classe TypeScript" "RF05,Dominio,SomenteCodigo"

                # Fatia RF06: pagamento em escrow
                pagamento = component "Pagamento" "Entidade de domínio com ciclo PENDENTE -> RETIDO -> LIBERADO." "TypeScript" "RF06,Dominio"
                realizarPagamento = component "RealizarPagamento" "Valida o cliente do contrato, cobra o valor acordado e retém o pagamento." "TypeScript" "RF06,Aplicacao"
                liberarPagamento = component "LiberarPagamento" "Libera pagamento retido e conclui contrato e projeto em uma transação." "TypeScript" "RF06,Aplicacao"
                consultarPagamento = component "ConsultarPagamento" "Consulta pagamento somente para participantes do contrato." "TypeScript" "RF06,Aplicacao"
                pagamentoRepository = component "PagamentoRepository" "Porta de saída para persistência dos pagamentos." "Interface TypeScript" "RF06,Porta"
                paymentGateway = component "PaymentGateway" "Porta de saída para cobrança e repasse." "Interface TypeScript" "RF06,Porta"
                postgresPagamentoRepository = component "PostgresPagamentoRepository" "Implementa PagamentoRepository sobre a tabela pagamentos." "node-postgres" "RF06,AdaptadorSaida"
                fakePaymentAdapter = component "FakePaymentAdapter" "Simula cobrança e repasse síncronos para a execução local." "TypeScript" "RF06,AdaptadorSaida"
                statusPagamento = component "StatusPagamento" "Enumeração: PENDENTE, RETIDO e LIBERADO." "Tipo TypeScript" "RF06,Dominio,SomenteCodigo"

                # Fatia RF01: adaptadores de entrada
                usuariosController = component "UsuariosController" "POST /usuarios: converte a requisição em chamada ao caso de uso Cadastrar." "Express Router" "RF01,AdaptadorEntrada"
                sessoesController = component "SessoesController" "POST /sessoes: converte a requisição em chamada ao caso de uso Autenticar." "Express Router" "RF01,AdaptadorEntrada"
                authMiddleware = component "AuthMiddleware" "Lê o token Bearer, identifica o usuário e aplica os perfis aceitos pela rota." "Express Middleware" "RF01,AdaptadorEntrada"
                errorMiddleware = component "ErrorMiddleware" "Mapeia erros de domínio para 400, 401, 403, 404 e 409 com mensagem em JSON." "Express Middleware" "RF01,AdaptadorEntrada"

                # Fatia RF01: aplicação
                cadastrar = component "Cadastrar" "Caso de uso: cadastra Cliente ou Freelancer, com e-mail único e senha em hash." "TypeScript" "RF01,Aplicacao"
                autenticar = component "Autenticar" "Caso de uso: valida as credenciais e emite o token de acesso." "TypeScript" "RF01,Aplicacao"
                usuarioRepository = component "UsuarioRepository" "Porta de saída: buscarPorEmail, buscarPorId e incluir." "Interface TypeScript" "RF01,Porta"
                tokenService = component "TokenService" "Porta de saída: emitir e verificar token." "Interface TypeScript" "RF01,Porta"
                senhaHasher = component "SenhaHasher" "Porta de saída: gerar e comparar hash de senha." "Interface TypeScript" "RF01,Porta"

                # Fatia RF01: domínio (visão de Código)
                usuario = component "Usuario" "Entidade com id, nome, email, senhaHash e um único perfil (RN01)." "Classe TypeScript" "RF01,Dominio,SomenteCodigo"
                perfilUsuario = component "PerfilUsuario" "Enumeração: CLIENTE, FREELANCER e ADMINISTRADOR." "Tipo TypeScript" "RF01,Dominio,SomenteCodigo"
                errosDominio = component "ErroDominio" "Classe base de ErroValidacao, ErroNaoAutenticado, ErroSemPermissao, ErroNaoEncontrado e ErroConflito." "Classes TypeScript" "RF01,Dominio,SomenteCodigo"

                # Fatia RF01: adaptadores de saída
                postgresUsuarioRepository = component "PostgresUsuarioRepository" "Persiste usuários no PostgreSQL." "node-postgres" "RF01,AdaptadorSaida"
                seedAdministrador = component "SeedAdministrador" "Carga inicial idempotente do Administrador." "node-postgres" "RF01,AdaptadorSaida"
                jwtTokenService = component "JwtTokenService" "Emite e verifica JWT HS256, com expiração configurável (padrão: 1 hora)." "jsonwebtoken" "RF01,AdaptadorSaida"
                bcryptSenhaHasher = component "BcryptSenhaHasher" "Gera e compara hashes bcrypt." "bcryptjs" "RF01,AdaptadorSaida"

                # Fatia RF02 e RF03: projetos
                rotasProjetos = component "Rotas de Projetos" "POST e GET /projetos, GET /projetos/meus, GET /projetos/{id} e POST /projetos/{id}/cancelamento." "Express Router" "RF02,AdaptadorEntrada"
                publicarProjeto = component "PublicarProjeto" "Caso de uso: somente Cliente publica; o projeto nasce ABERTO (RF02)." "TypeScript" "RF02,Aplicacao"
                cancelarProjeto = component "CancelarProjeto" "Caso de uso: o dono cancela projeto ABERTO e as propostas PENDENTES viram RECUSADA (RF02, RN07)." "TypeScript" "RF02,Aplicacao"
                listarProjetos = component "ListarProjetos" "Caso de uso: lista somente projetos ABERTO, com filtros de habilidade e faixa de orçamento (RF03)." "TypeScript" "RF02,Aplicacao"
                listarMeusProjetos = component "ListarMeusProjetos" "Caso de uso: projetos do cliente autenticado, em qualquer status." "TypeScript" "RF02,Aplicacao"
                obterProjeto = component "ObterProjeto" "Caso de uso: detalhe de um projeto pelo id (RF03)." "TypeScript" "RF02,Aplicacao"
                projetoRepository = component "ProjetoRepository" "Porta de saída: salvar, buscarPorId, listarAbertos e listarPorCliente." "Interface TypeScript" "RF02,Porta"
                postgresProjetoRepository = component "PostgresProjetoRepository" "Implementa ProjetoRepository e ProjetoConsulta sobre a tabela projetos." "node-postgres" "RF02,AdaptadorSaida"
                inMemoryProjetoRepository = component "InMemoryProjetoRepository" "Implementa ProjetoRepository e ProjetoConsulta em memória, para os testes sem banco (RNF07)." "TypeScript" "RF02,AdaptadorSaida,SomenteCodigo"

                # Fatia RF02 e RF03: domínio (visão de Código)
                projeto = component "Projeto" "Entidade com cliente, título, descrição, orçamento, prazo desejado, habilidades e status. Transições: cancelar, iniciar e concluir." "Classe TypeScript" "RF02,Dominio,SomenteCodigo"
                statusProjeto = component "StatusProjeto" "Enumeração: ABERTO, EM_ANDAMENTO, CONCLUIDO e CANCELADO." "Tipo TypeScript" "RF02,Dominio,SomenteCodigo"

                # Visão geral de Componentes: cada área reúne as classes detalhadas nas fatias acima
                areaAcesso = component "Segurança de Acesso" "Middlewares que validam o token e o perfil nas rotas protegidas." "Express Middleware" "Area,Area de Middleware"
                areaErros = component "Tratamento de Erros" "Middleware que converte erros de domínio em respostas HTTP padronizadas." "Express Middleware" "Area,Area de Middleware"
                areaUsuarios = component "Usuários e Autenticação" "RF01: cadastro, login e carga inicial do Administrador." "Express Router + TypeScript" "Area,Area de Negocio"
                areaProjetos = component "Projetos" "RF02 e RF03: publicar, cancelar, listar com filtros e detalhar projetos." "Express Router + TypeScript" "Area,Area de Negocio"
                areaPropostas = component "Propostas" "RF04 e RF05: enviar proposta e ver as propostas recebidas." "Express Router + TypeScript" "Area,Area de Negocio"
                areaContratos = component "Contratos" "RF05: aceitar proposta, gerar e consultar contratos." "Express Router + TypeScript" "Area,Area de Negocio"
                areaPagamentos = component "Pagamentos" "RF06: pagar com retenção, consultar e liberar após a entrega." "Express Router + TypeScript" "Area,Area de Negocio"
                areaSeguranca = component "Token e Senha" "Adaptadores que emitem e verificam JWT e geram hash de senha." "jsonwebtoken + bcryptjs" "Area,Area de Saida"
                areaPersistencia = component "Persistência" "Repositórios e transações que implementam as portas de dados." "node-postgres" "Area,Area de Saida"
                areaNotificacoes = component "Notificações" "RF07: adaptador que simula e-mails, registrando-os no console." "TypeScript" "Area,Area de Saida"
                areaGateway = component "Pagamento Simulado" "RF06: adaptador que simula a cobrança e o repasse." "TypeScript" "Area,Area de Saida"
            }
            db = container "Banco de Dados" "Armazena usuários, projetos, propostas, contratos e pagamentos." "PostgreSQL" "Database"
        }

        # Relações no nível de contexto
        cliente -> freelahub "Publica projetos, avalia propostas e paga freelancers" "Navegador web (HTTPS)"
        freelancer -> freelahub "Busca projetos, envia propostas e entrega trabalhos" "Navegador web (HTTPS)"
        admin -> freelahub "Modera a plataforma" "Navegador web (HTTPS)"
        freelahub -> gatewayPagamento "Solicita cobranças e repasses" "HTTPS/REST"
        freelahub -> servicoEmail "Envia notificações" "HTTPS/REST"
        gatewayPagamento -> freelahub "Confirma status de pagamento" "Webhook HTTPS"
        servicoEmail -> cliente "Entrega notificações por e-mail" "SMTP"
        servicoEmail -> freelancer "Entrega notificações por e-mail" "SMTP"

        # Relações no nível de container
        cliente -> freelahub.webapp "Publica projetos e contrata freelancers" "HTTPS"
        freelancer -> freelahub.webapp "Busca projetos e envia propostas" "HTTPS"
        admin -> freelahub.webapp "Modera a plataforma" "HTTPS"
        freelahub.webapp -> freelahub.api "Faz requisições" "JSON/HTTPS (REST) + JWT"
        freelahub.api -> freelahub.db "Lê e grava dados" "SQL"
        freelahub.api -> gatewayPagamento "Cria cobranças e repasses" "HTTPS/REST"
        freelahub.api -> servicoEmail "Envia e-mails" "HTTPS/REST"
        gatewayPagamento -> freelahub.api "Notifica pagamento confirmado" "Webhook HTTPS"

        # Relações no nível de componente: propostas e notificações
        freelahub.webapp -> freelahub.api.rotasPropostas "Envia e consulta propostas" "JSON/HTTPS (REST) + JWT"
        freelahub.api.rotasPropostas -> freelahub.api.enviarProposta "Executa" "Chamada de método"
        freelahub.api.rotasPropostas -> freelahub.api.listarPropostas "Executa" "Chamada de método"
        freelahub.api.enviarProposta -> freelahub.api.proposta "Cria" "Chamada de método"
        freelahub.api.enviarProposta -> freelahub.api.projetoConsulta "Consulta status e dono do projeto" "Chamada de método"
        freelahub.api.enviarProposta -> freelahub.api.propostaRepository "Verifica duplicidade e salva" "Chamada de método"
        freelahub.api.enviarProposta -> freelahub.api.notificationService "Notifica nova proposta" "Chamada de método"
        freelahub.api.listarPropostas -> freelahub.api.projetoConsulta "Verifica o dono do projeto" "Chamada de método"
        freelahub.api.listarPropostas -> freelahub.api.propostaRepository "Lista por projeto" "Chamada de método"
        freelahub.api.listarPropostas -> freelahub.api.usuarioRepository "Lê o nome do freelancer" "Chamada de método"
        freelahub.api.rotasPropostas -> freelahub.api.authMiddleware "Exige token" "Middleware Express"
        freelahub.api.rotasPropostas -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.proposta -> freelahub.api.statusProposta "Possui um" "Tipo TypeScript"
        freelahub.api.proposta -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.propostaRepository -> freelahub.api.proposta "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.postgresPropostaRepository -> freelahub.api.proposta "Mapeia" "Tipo TypeScript"
        freelahub.api.postgresPropostaRepository -> freelahub.api.propostaRepository "Implementa" "Implementação de interface"
        freelahub.api.consoleNotification -> freelahub.api.notificationService "Implementa" "Implementação de interface"
        freelahub.api.postgresPropostaRepository -> freelahub.db "Lê e grava propostas" "SQL"
        freelahub.api.consoleNotification -> servicoEmail "Simula o envio (mensagem registrada no console)" "Chamada em processo (simulado)"

        # Relações da Aplicação Web
        cliente -> freelahub.webapp.roteamento "Publica projetos, avalia propostas, paga e confirma entregas" "HTTPS"
        freelancer -> freelahub.webapp.roteamento "Busca projetos, envia propostas e acompanha contratos" "HTTPS"
        admin -> freelahub.webapp.roteamento "Entra no sistema (moderação prevista no RF10)" "HTTPS"
        freelahub.webapp.roteamento -> freelahub.webapp.sessao "Consulta perfil e token" "React"
        freelahub.webapp.roteamento -> freelahub.webapp.paginasAutenticacao "Renderiza" "React"
        freelahub.webapp.roteamento -> freelahub.webapp.paginaInicial "Renderiza" "React"
        freelahub.webapp.paginaInicial -> freelahub.webapp.sessao "Consulta e encerra a sessão" "React"
        freelahub.webapp.roteamento -> freelahub.webapp.paginasProjetos "Renderiza" "React"
        freelahub.webapp.roteamento -> freelahub.webapp.paginasPropostas "Renderiza" "React"
        freelahub.webapp.roteamento -> freelahub.webapp.paginasContratos "Renderiza" "React"
        freelahub.webapp.paginasAutenticacao -> freelahub.webapp.sessao "Inicia e encerra a sessão" "React"
        freelahub.webapp.paginasAutenticacao -> freelahub.webapp.clienteApi "Chama as portas da API por recurso" "Hooks React (TanStack Query)"
        freelahub.webapp.paginasProjetos -> freelahub.webapp.clienteApi "Chama as portas da API por recurso" "Hooks React (TanStack Query)"
        freelahub.webapp.paginasPropostas -> freelahub.webapp.clienteApi "Chama as portas da API por recurso" "Hooks React (TanStack Query)"
        freelahub.webapp.paginasContratos -> freelahub.webapp.clienteApi "Chama as portas da API por recurso" "Hooks React (TanStack Query)"
        freelahub.webapp.clienteApi -> freelahub.webapp.sessao "Obtém o token" "React"
        freelahub.webapp.clienteApi -> freelahub.api "Faz requisições" "JSON/HTTPS (REST) + JWT"

        # Relações da fatia RF05
        freelahub.webapp.clienteApi -> freelahub.api.contratoController "Aceita propostas, consulta contratos e realiza pagamentos" "JSON/HTTPS (REST) + JWT"
        freelahub.api.contratoController -> freelahub.api.authMiddleware "Protege as rotas" "Middleware Express"
        freelahub.api.contratoController -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.contratoController -> freelahub.api.aceitarProposta "Executa" "Chamada de método"
        freelahub.api.contratoController -> freelahub.api.consultarContratos "Executa" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.contrato "Gera" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.proposta "Aceita e recusa" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.contratoRepository "Salva o contrato" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.unidadeDeTrabalho "Executa em transação" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.propostaRepository "Atualiza propostas" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.projetoConsulta "Consulta dono e status" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.projetoInicio "Inicia o projeto" "Chamada de método"
        freelahub.api.aceitarProposta -> freelahub.api.notificationService "Notifica freelancers" "Chamada de método"
        freelahub.api.consultarContratos -> freelahub.api.contratoRepository "Consulta" "Chamada de método"
        freelahub.api.postgresContratoRepository -> freelahub.api.contratoRepository "Implementa" "Implementação de interface"
        freelahub.api.postgresUnidadeDeTrabalho -> freelahub.api.unidadeDeTrabalho "Implementa" "Implementação de interface"
        freelahub.api.postgresProjetoInicio -> freelahub.api.projetoInicio "Implementa" "Implementação de interface"
        freelahub.api.postgresContratoRepository -> freelahub.db "Lê e grava contratos" "SQL"
        freelahub.api.postgresUnidadeDeTrabalho -> freelahub.db "Controla transações" "SQL"
        freelahub.api.postgresProjetoInicio -> freelahub.db "Atualiza o status do projeto" "SQL"
        freelahub.api.contrato -> freelahub.api.statusContrato "Possui um" "Tipo TypeScript"
        freelahub.api.contrato -> freelahub.api.contratoJaConcluidoError "Lança" "Exceção TypeScript"
        freelahub.api.contrato -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.contratoJaConcluidoError -> freelahub.api.errosDominio "Especializa" "Exceção TypeScript"
        freelahub.api.contratoRepository -> freelahub.api.contrato "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.contrato -> freelahub.api.proposta "Copia valor e prazo" "Tipo TypeScript"

        # Relações da fatia RF06
        freelahub.api.contratoController -> freelahub.api.realizarPagamento "Inicia cobrança" "Chamada de método"
        freelahub.api.contratoController -> freelahub.api.consultarPagamento "Executa" "Chamada de método"
        freelahub.api.contratoController -> freelahub.api.liberarPagamento "Confirma entrega" "Chamada de método"
        freelahub.api.realizarPagamento -> freelahub.api.pagamento "Cria e retém" "Chamada de método"
        freelahub.api.realizarPagamento -> freelahub.api.contratoRepository "Consulta contrato e cliente" "Chamada de método"
        freelahub.api.realizarPagamento -> freelahub.api.pagamentoRepository "Busca e salva o pagamento" "Chamada de método"
        freelahub.api.realizarPagamento -> freelahub.api.paymentGateway "Cobra o valor do contrato" "Chamada de método"
        freelahub.api.realizarPagamento -> freelahub.api.unidadeDeTrabalho "Executa em transação" "Chamada de método"
        freelahub.api.consultarPagamento -> freelahub.api.contratoRepository "Verifica participação" "Chamada de método"
        freelahub.api.consultarPagamento -> freelahub.api.pagamentoRepository "Consulta" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.pagamento "Libera" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.contratoRepository "Conclui contrato" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.projetoRepository "Conclui projeto" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.pagamentoRepository "Busca e salva o pagamento" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.paymentGateway "Repassa ao freelancer" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.unidadeDeTrabalho "Conclui em transação" "Chamada de método"
        freelahub.api.liberarPagamento -> freelahub.api.notificationService "Notifica o freelancer" "Chamada de método"
        freelahub.api.postgresPagamentoRepository -> freelahub.api.pagamentoRepository "Implementa" "Implementação de interface"
        freelahub.api.fakePaymentAdapter -> freelahub.api.paymentGateway "Implementa" "Implementação de interface"
        freelahub.api.postgresPagamentoRepository -> freelahub.db "Lê e grava pagamentos" "SQL"
        freelahub.api.postgresPagamentoRepository -> freelahub.api.pagamento "Mapeia" "Tipo TypeScript"
        freelahub.api.pagamentoRepository -> freelahub.api.pagamento "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.pagamento -> freelahub.api.statusPagamento "Possui um" "Tipo TypeScript"
        freelahub.api.pagamento -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.fakePaymentAdapter -> gatewayPagamento "Simula a integração local; substituível por adaptador real" "Chamada em processo (simulado)"

        # Relações da fatia RF01
        freelahub.webapp -> freelahub.api.usuariosController "Cadastra usuário" "JSON/HTTPS (REST)"
        freelahub.webapp -> freelahub.api.sessoesController "Faz login" "JSON/HTTPS (REST)"
        freelahub.api.usuariosController -> freelahub.api.cadastrar "Chama" "Chamada de método"
        freelahub.api.sessoesController -> freelahub.api.autenticar "Chama" "Chamada de método"
        freelahub.api.authMiddleware -> freelahub.api.tokenService "Verifica token" "Chamada de método"
        freelahub.api.usuariosController -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.sessoesController -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.authMiddleware -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.cadastrar -> freelahub.api.usuarioRepository "Consulta e inclui usuário" "Chamada de método"
        freelahub.api.cadastrar -> freelahub.api.senhaHasher "Gera hash" "Chamada de método"
        freelahub.api.cadastrar -> freelahub.api.usuario "Valida e cria" "Chamada de método"
        freelahub.api.autenticar -> freelahub.api.usuarioRepository "Busca por e-mail" "Chamada de método"
        freelahub.api.autenticar -> freelahub.api.senhaHasher "Compara hash" "Chamada de método"
        freelahub.api.autenticar -> freelahub.api.tokenService "Emite token" "Chamada de método"
        freelahub.api.usuario -> freelahub.api.perfilUsuario "Possui um" "Tipo TypeScript"
        freelahub.api.usuario -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.cadastrar -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.autenticar -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.usuarioRepository -> freelahub.api.usuario "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.tokenService -> freelahub.api.perfilUsuario "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.postgresUsuarioRepository -> freelahub.api.usuarioRepository "Implementa" "Implementação de interface"
        freelahub.api.postgresUsuarioRepository -> freelahub.api.usuario "Mapeia" "Tipo TypeScript"
        freelahub.api.jwtTokenService -> freelahub.api.tokenService "Implementa" "Implementação de interface"
        freelahub.api.bcryptSenhaHasher -> freelahub.api.senhaHasher "Implementa" "Implementação de interface"
        freelahub.api.seedAdministrador -> freelahub.api.senhaHasher "Gera hash" "Chamada de método"
        freelahub.api.seedAdministrador -> freelahub.api.usuario "Valida" "Chamada de método"
        freelahub.api.cadastrar -> freelahub.api.perfilUsuario "Valida o perfil" "Tipo TypeScript"
        freelahub.api.autenticar -> freelahub.api.usuario "Usa regras de e-mail e senha" "Chamada de método"
        freelahub.api.autenticar -> freelahub.api.cadastrar "Reusa a conversão para UsuarioPublico" "Chamada de método"
        freelahub.api.authMiddleware -> freelahub.api.errosDominio "Cria" "Exceção TypeScript"
        freelahub.api.authMiddleware -> freelahub.api.perfilUsuario "Compara o perfil" "Tipo TypeScript"
        freelahub.api.errorMiddleware -> freelahub.api.errosDominio "Converte em resposta HTTP" "Exceção TypeScript"
        freelahub.api.jwtTokenService -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.jwtTokenService -> freelahub.api.perfilUsuario "Valida o perfil do token" "Tipo TypeScript"
        freelahub.api.postgresUsuarioRepository -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresUsuarioRepository -> freelahub.api.perfilUsuario "Tipa o perfil lido" "Tipo TypeScript"
        freelahub.api.seedAdministrador -> freelahub.api.perfilUsuario "Usa ADMINISTRADOR" "Tipo TypeScript"
        freelahub.api.postgresUsuarioRepository -> freelahub.db "Lê e grava usuários" "SQL"
        freelahub.api.seedAdministrador -> freelahub.db "Insere Administrador" "SQL"

        # Relações da fatia RF02 e RF03
        freelahub.webapp.clienteApi -> freelahub.api.rotasProjetos "Publica, lista, detalha e cancela projetos" "JSON/HTTPS (REST) + JWT"
        freelahub.api.rotasProjetos -> freelahub.api.authMiddleware "Exige token" "Middleware Express"
        freelahub.api.rotasProjetos -> freelahub.api.errorMiddleware "Encaminha erros" "Exceção TypeScript"
        freelahub.api.rotasProjetos -> freelahub.api.publicarProjeto "Executa" "Chamada de método"
        freelahub.api.rotasProjetos -> freelahub.api.cancelarProjeto "Executa" "Chamada de método"
        freelahub.api.rotasProjetos -> freelahub.api.listarProjetos "Executa" "Chamada de método"
        freelahub.api.rotasProjetos -> freelahub.api.listarMeusProjetos "Executa" "Chamada de método"
        freelahub.api.rotasProjetos -> freelahub.api.obterProjeto "Executa" "Chamada de método"
        freelahub.api.publicarProjeto -> freelahub.api.projeto "Cria" "Chamada de método"
        freelahub.api.publicarProjeto -> freelahub.api.projetoRepository "Salva" "Chamada de método"
        freelahub.api.cancelarProjeto -> freelahub.api.projeto "Cancela" "Chamada de método"
        freelahub.api.cancelarProjeto -> freelahub.api.projetoRepository "Busca e salva" "Chamada de método"
        freelahub.api.cancelarProjeto -> freelahub.api.propostaRepository "Recusa as propostas pendentes" "Chamada de método"
        freelahub.api.cancelarProjeto -> freelahub.api.unidadeDeTrabalho "Grava projeto e propostas em uma transação" "Chamada de método"
        freelahub.api.listarProjetos -> freelahub.api.projetoRepository "Lista abertos com filtros" "Chamada de método"
        freelahub.api.listarMeusProjetos -> freelahub.api.projetoRepository "Lista por cliente" "Chamada de método"
        freelahub.api.obterProjeto -> freelahub.api.projetoRepository "Busca por id" "Chamada de método"
        freelahub.api.publicarProjeto -> freelahub.api.usuarioRepository "Lê o nome do cliente" "Chamada de método"
        freelahub.api.cancelarProjeto -> freelahub.api.usuarioRepository "Lê o nome do cliente" "Chamada de método"
        freelahub.api.listarProjetos -> freelahub.api.usuarioRepository "Lê o nome do cliente" "Chamada de método"
        freelahub.api.listarMeusProjetos -> freelahub.api.usuarioRepository "Lê o nome do cliente" "Chamada de método"
        freelahub.api.obterProjeto -> freelahub.api.usuarioRepository "Lê o nome do cliente" "Chamada de método"
        freelahub.api.projeto -> freelahub.api.statusProjeto "Possui um" "Tipo TypeScript"
        freelahub.api.projeto -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.projetoRepository -> freelahub.api.projeto "Assinaturas usam" "Tipo TypeScript"
        freelahub.api.postgresProjetoRepository -> freelahub.api.projetoRepository "Implementa" "Implementação de interface"
        freelahub.api.postgresProjetoRepository -> freelahub.api.projetoConsulta "Implementa" "Implementação de interface"
        freelahub.api.postgresProjetoRepository -> freelahub.api.projeto "Mapeia" "Tipo TypeScript"
        freelahub.api.postgresProjetoRepository -> freelahub.db "Lê e grava projetos" "SQL"
        freelahub.api.inMemoryProjetoRepository -> freelahub.api.projetoRepository "Implementa" "Implementação de interface"
        freelahub.api.inMemoryProjetoRepository -> freelahub.api.projetoConsulta "Implementa" "Implementação de interface"

        # Relações conferidas com os imports do código
        freelahub.api.aceitarProposta -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.cancelarProjeto -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.consultarContratos -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.consultarPagamento -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.enviarProposta -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.liberarPagamento -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.listarMeusProjetos -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.listarProjetos -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.listarPropostas -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.obterProjeto -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresContratoRepository -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresPagamentoRepository -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresProjetoInicio -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresProjetoRepository -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.postgresPropostaRepository -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.publicarProjeto -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.realizarPagamento -> freelahub.api.errosDominio "Lança" "Exceção TypeScript"
        freelahub.api.consultarPagamento -> freelahub.api.pagamento "Retorna" "Tipo TypeScript"
        freelahub.api.contratoController -> freelahub.api.contratoRepository "Usa o tipo ContratoDetalhado" "Tipo TypeScript"
        freelahub.api.contratoController -> freelahub.api.pagamento "Converte em JSON" "Tipo TypeScript"
        freelahub.api.contratoController -> freelahub.api.perfilUsuario "Exige o perfil CLIENTE" "Tipo TypeScript"
        freelahub.api.liberarPagamento -> freelahub.api.contrato "Conclui" "Chamada de método"
        freelahub.api.listarMeusProjetos -> freelahub.api.perfilUsuario "Verifica o perfil" "Tipo TypeScript"
        freelahub.api.listarPropostas -> freelahub.api.proposta "Retorna os dados" "Tipo TypeScript"
        freelahub.api.postgresContratoRepository -> freelahub.api.contrato "Mapeia" "Tipo TypeScript"
        freelahub.api.projetoConsulta -> freelahub.api.projeto "Usa o tipo StatusProjeto" "Tipo TypeScript"
        freelahub.api.publicarProjeto -> freelahub.api.perfilUsuario "Verifica o perfil" "Tipo TypeScript"
        freelahub.api.rotasPropostas -> freelahub.api.proposta "Converte os dados em JSON" "Tipo TypeScript"

        # Relações da visão geral de Componentes
        freelahub.webapp -> freelahub.api.areaUsuarios "Cadastra usuário e faz login" "JSON/HTTPS (REST)"
        freelahub.webapp -> freelahub.api.areaProjetos "Publica, busca e cancela projetos" "JSON/HTTPS (REST) + JWT"
        freelahub.webapp -> freelahub.api.areaPropostas "Envia e consulta propostas" "JSON/HTTPS (REST) + JWT"
        freelahub.webapp -> freelahub.api.areaContratos "Aceita propostas e consulta contratos" "JSON/HTTPS (REST) + JWT"
        freelahub.webapp -> freelahub.api.areaPagamentos "Paga, consulta e confirma a entrega" "JSON/HTTPS (REST) + JWT"
        freelahub.api.areaProjetos -> freelahub.api.areaAcesso "Protege as rotas com" "Middleware Express"
        freelahub.api.areaPropostas -> freelahub.api.areaAcesso "Protege as rotas com" "Middleware Express"
        freelahub.api.areaContratos -> freelahub.api.areaAcesso "Protege as rotas com" "Middleware Express"
        freelahub.api.areaPagamentos -> freelahub.api.areaAcesso "Protege as rotas com" "Middleware Express"
        freelahub.api.areaUsuarios -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaProjetos -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaPropostas -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaContratos -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaPagamentos -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaAcesso -> freelahub.api.areaErros "Encaminha erros" "Middleware Express"
        freelahub.api.areaAcesso -> freelahub.api.areaSeguranca "Verifica o token por porta" "Chamada de método"
        freelahub.api.areaUsuarios -> freelahub.api.areaSeguranca "Emite token e trata senha por portas" "Chamada de método"
        freelahub.api.areaUsuarios -> freelahub.api.areaPersistencia "Lê e grava por portas" "Chamada de método"
        freelahub.api.areaProjetos -> freelahub.api.areaPersistencia "Lê e grava por portas" "Chamada de método"
        freelahub.api.areaPropostas -> freelahub.api.areaPersistencia "Lê e grava por portas" "Chamada de método"
        freelahub.api.areaContratos -> freelahub.api.areaPersistencia "Lê e grava por portas" "Chamada de método"
        freelahub.api.areaPagamentos -> freelahub.api.areaPersistencia "Lê e grava por portas" "Chamada de método"
        freelahub.api.areaPropostas -> freelahub.api.areaNotificacoes "Notifica nova proposta por porta" "Chamada de método"
        freelahub.api.areaContratos -> freelahub.api.areaNotificacoes "Notifica aceite e recusa por porta" "Chamada de método"
        freelahub.api.areaPagamentos -> freelahub.api.areaNotificacoes "Notifica pagamento liberado por porta" "Chamada de método"
        freelahub.api.areaPagamentos -> freelahub.api.areaGateway "Cobra e libera por porta" "Chamada de método"
        freelahub.api.areaUsuarios -> freelahub.db "Insere o Administrador inicial" "SQL"
        freelahub.api.areaPersistencia -> freelahub.db "Lê e grava dados" "SQL"
        freelahub.api.areaNotificacoes -> servicoEmail "Simula o envio, sem chamada externa" "Chamada em processo (simulado)"
        freelahub.api.areaGateway -> gatewayPagamento "Simula a integração, sem chamada externa" "Chamada em processo (simulado)"
    }

    views {
        systemContext freelahub "Contexto" {
            title "Contexto (C4 nível 1): FreelaHub"
            include *
            autolayout lr 300 200
            description "Diagrama de Contexto (C4 nível 1) do FreelaHub."
        }

        container freelahub "Containers" {
            title "Containers (C4 nível 2): FreelaHub"
            include *
            exclude "servicoEmail -> cliente"
            exclude "servicoEmail -> freelancer"
            autolayout lr 400 300
            description "Diagrama de Containers (C4 nível 2) do FreelaHub."
        }

        component freelahub.api "Componentes_Geral" {
            title "Componentes (C4 nível 3): visão geral da API Backend"
            include element.tag==Area
            include freelahub.webapp freelahub.db gatewayPagamento servicoEmail
            autolayout lr 900 200
            description "Todas as funcionalidades da API, do RF01 ao RF07, agrupadas por área. As classes de cada área estão nos diagramas por fatia."
        }

        component freelahub.api "Codigo_Completo" {
            title "Código (C4 nível 4): visão completa da API Backend"
            include element.tag==AdaptadorEntrada
            include element.tag==Aplicacao
            include element.tag==Porta
            include element.tag==Dominio
            include element.tag==AdaptadorSaida
            exclude freelahub.api.inMemoryProjetoRepository
            autolayout lr 400 100
            description "Rotas, middlewares, casos de uso, portas, adaptadores e domínio, do RF01 ao RF07. Os adaptadores de teste em memória não aparecem."
        }

        component freelahub.api "RF04_Componentes" {
            title "Componentes (C4 nível 3): API Backend, Propostas e Notificações (RF04 e RF07)"
            include freelahub.webapp freelahub.db servicoEmail
            include freelahub.api.rotasPropostas freelahub.api.enviarProposta freelahub.api.listarPropostas freelahub.api.proposta
            include freelahub.api.propostaRepository freelahub.api.projetoConsulta freelahub.api.notificationService
            include freelahub.api.postgresPropostaRepository freelahub.api.postgresProjetoRepository freelahub.api.consoleNotification
            include freelahub.api.usuarioRepository freelahub.api.authMiddleware freelahub.api.errorMiddleware
            autolayout tb 400 150
            description "Diagrama de Componentes (C4 nível 3) da API: fatia de propostas e notificações (RF04 e RF07)."
        }

        component freelahub.webapp "ComponentesWeb" {
            title "Componentes (C4 nível 3): Aplicação Web"
            include *
            autolayout lr 300 100
            description "Diagrama de Componentes (C4 nível 3) da Aplicação Web."
        }

        component freelahub.api "RF05_Componentes" {
            title "Componentes (C4 nível 3): API Backend, Aceite de Proposta e Contratos (RF05)"
            include element.tag==RF05
            exclude element.tag==SomenteCodigo
            include freelahub.api.proposta freelahub.api.propostaRepository freelahub.api.projetoConsulta freelahub.api.notificationService
            include freelahub.api.authMiddleware freelahub.api.errorMiddleware
            include freelahub.webapp freelahub.db
            autolayout tb 400 150
            description "Diagrama de Componentes (C4 nível 3) da fatia RF05: aceite de proposta e contratos."
        }

        component freelahub.api "RF05_Codigo" {
            title "Código (C4 nível 4): exemplo detalhado, Aceite de Proposta e Contratos (RF05)"
            include element.tag==RF05
            include freelahub.api.proposta freelahub.api.propostaRepository freelahub.api.projetoConsulta freelahub.api.notificationService freelahub.api.errosDominio
            autolayout tb 400 300
            description "Exemplo detalhado de nível 4: o aceite de proposta é a parte mais crítica do fluxo, porque altera proposta, projeto e contrato em uma única transação."
        }


        component freelahub.api "RF06_Componentes" {
            title "Componentes (C4 nível 3): API Backend, Pagamento (RF06)"
            include freelahub.api.contratoController freelahub.api.realizarPagamento freelahub.api.liberarPagamento freelahub.api.consultarPagamento
            include freelahub.api.pagamento freelahub.api.pagamentoRepository freelahub.api.paymentGateway freelahub.api.notificationService
            include freelahub.api.postgresPagamentoRepository freelahub.api.fakePaymentAdapter
            include freelahub.api.authMiddleware freelahub.api.errorMiddleware
            include freelahub.webapp freelahub.db gatewayPagamento
            autolayout tb 400 150
            description "Diagrama de Componentes (C4 nível 3) da fatia RF06: pagamento em escrow. O webhook do gateway faz parte da arquitetura alvo e não é implementado na versão simulada (ADR-006)."
        }


        component freelahub.api "RF01_Componentes" {
            title "Componentes (C4 nível 3): API Backend, Cadastro e Autenticação (RF01)"
            include element.tag==RF01
            exclude element.tag==SomenteCodigo
            include freelahub.webapp freelahub.db
            autolayout lr 400 300
            description "Diagrama de Componentes (C4 nível 3) da fatia RF01: cadastro e autenticação."
        }

        component freelahub.api "Codigo_Geral" {
            title "Código (C4 nível 4): visão geral da API Backend (domínio, portas e adaptadores de saída)"
            include element.tag==Porta
            include element.tag==Dominio
            include element.tag==AdaptadorSaida
            exclude freelahub.api.seedAdministrador
            exclude freelahub.api.inMemoryProjetoRepository
            exclude freelahub.api.errosDominio
            exclude freelahub.api.contratoJaConcluidoError
            autolayout lr 300 100
            description "Domínio, portas e adaptadores de saída de todas as fatias (RF01 a RF07). Os casos de uso aparecem nos diagramas de Componentes, e o RF05 tem o exemplo detalhado de nível 4."
        }


        component freelahub.api "RF02_Componentes" {
            title "Componentes (C4 nível 3): API Backend, Projetos (RF02 e RF03)"
            include element.tag==RF02
            exclude element.tag==SomenteCodigo
            include freelahub.webapp freelahub.db
            include freelahub.api.authMiddleware freelahub.api.errorMiddleware
            include freelahub.api.usuarioRepository freelahub.api.propostaRepository freelahub.api.projetoConsulta freelahub.api.unidadeDeTrabalho
            autolayout tb 400 150
            description "Diagrama de Componentes (C4 nível 3) da API: fatia de projetos (RF02 e RF03)."
        }


        styles {
            element "Person" {
                shape Person
                background #08427b
                color #ffffff
            }
            element "Software System" {
                background #1168bd
                color #ffffff
            }
            element "Externo" {
                background #999999
                color #ffffff
            }
            element "Container" {
                background #438dd5
                color #ffffff
            }
            element "Database" {
                shape Cylinder
            }
            # Largura para o maior nome de classe caber em uma linha no Structurizr
            element "Component" {
                width 660
                height 320
                background #85bbf0
                color #000000
            }
            element "Dominio" {
                background #1b6e3c
                color #ffffff
            }
            element "Aplicacao" {
                background #2f6fb3
                color #ffffff
            }
            element "Porta" {
                background #f2c14e
                color #000000
                shape RoundedBox
            }
            element "AdaptadorEntrada" {
                background #b9d7f2
                color #000000
            }
            element "AdaptadorSaida" {
                background #d9d9d9
                color #000000
            }
            element "Area de Middleware" {
                background #b9d7f2
                color #000000
            }
            element "Area de Negocio" {
                background #2f6fb3
                color #ffffff
            }
            element "Area de Saida" {
                background #d9d9d9
                color #000000
            }
            element "Browser" {
                shape WebBrowser
            }
            # Caixas (boundaries) do sistema e dos containers: nome visível em azul escuro.
            element "Boundary" {
                color #0b4884
                strokeWidth 2
            }
            relationship "Relationship" {
                color #555555
                thickness 2
            }
        }
    }
}
