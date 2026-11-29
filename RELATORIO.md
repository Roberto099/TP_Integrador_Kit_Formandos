# Relatorio de evidencias - Trabalho Pratico Integrador 01-06

Nome: Roberto Pereira   Data: 29/11/2026
URL do repositorio Git: https://github.com/Roberto099/TP_Integrador_Kit_Formandos

## E01 - Ambiente (1 valor)
Comandos e versoes observadas:

docker --verion -> Docker version 29.9.2
docker compose version -> Docker Compose version v5.7.0
git --version -> git version 2.56.1.windows.1

API encontra-se em -> app.py
testes encontra-se em -> tests/test_app.py
Compose encontra-se em -> compose.yaml
pipeline encontra-se em -> Jenkinsfile

## E02 - Dockerfile e container (3 valores)
Tag da imagem; docker ps; HTTP /health; utilizador efetivo do container:

Tag da imagem -> natixis-support:1.0
Porta do host -> 127.0.0.1:18080
Porta do container -> 8000

docker ps ->
CONTAINER ID   IMAGE                 COMMAND                  CREATED          STATUS          PORTS                       NAMES
d167af4cc1aa   natixis-support:1.0   "python -m uvicorn a…"   11 seconds ago   Up 10 seconds   127.0.0.1:18080->8000/tcp   tp-api

curl.exe http://127.0.0.1:18080/health -> {"status":"ok","service":"support-api","version":"1.0"}
docker exec tp-api id -> uid=1000(appuser) gid=1000(appuser) groups=1000(appuser)
docker logs --tail 15 tp-api, por exemplo -> INFO:     172.17.0.1:43968 - "GET /health HTTP/1.1" 200 OK

depois de executar docker rm -f tp-api ->
docker ps->
CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES

## E03 - Compose, DNS, healthcheck e volume (4 valores)
Resultado de docker compose config; health; teste checker -> api; contador antes/depois da recriacao:

docker compose config --quiet -> Corre sem erros

docker compose ps ->
NAME                       IMAGE                   COMMAND                  SERVICE   CREATED          STATUS                    PORTS
natixis-integrador-api-1   natixis-support:local   "python -m uvicorn a…"   api       41 seconds ago   Up 41 seconds (healthy)   127.0.0.1:18080->8000/tcp

docker compose --profile diagnostico run --rm checker -fsS http://api:8000/health -> {"status":"ok","service":"support-api-integrador","version":"1.0"}

primeiro curl.exe http://127.0.0.1:18080/visits -> {"visits":0}
depois de curl.exe -X POST http://127.0.0.1:18080/visits , segundo -> {"visits":1}
depois de docker compose up -d --force-recreate , terceiro -> {"visits":1}

Conclusão -> O contador não foi perdido porque os dados estão guardados no volume app-data, montado em /data, que permanece disponível mesmo quando o contentor é recriado.

## E04 - Incidente Docker (3 valores)
Sintoma, comandos de investigacao, causa-raiz, alteracao realizada, prova da recuperacao e contador preservado:

1. Sintoma -> Após aplicar o ficheiro incidente.yaml, o contentor da API ficou no estado unhealthy, apesar de aparecer como iniciado.

2. Comandos de diagnóstico->

Foram utilizados os seguintes comandos->

docker compose -f compose.yaml -f incidente.yaml ps ->
NAME                       IMAGE                   COMMAND                  SERVICE   CREATED              STATUS                          PORTS
natixis-integrador-api-1   natixis-support:local   "python -m uvicorn a…"   api       About a minute ago   Up About a minute (unhealthy)   127.0.0.1:18080->8000/tcp

docker compose -f compose.yaml -f incidente.yaml logs --tail 30 api -> api-1  | INFO:     Uvicorn running on http://0.0.0.0:8001 
docker compose -f compose.yaml -f incidente.yaml config -> A configuração efetiva mostrava que o mapeamento de portas continuava a encaminhar para a porta 8000 e que o healthcheck também testava a porta 8000. Apesar da aplicação estar a ouvir na porta 8001.

3. Causa-raiz -> O ficheiro incidente.yaml alterou a porta de escuta da API para 8001, enquanto o mapeamento de portas e o healthcheck continuaram configurados para 8000, provocando a falha na verificação de saúde.

4. Correção -> Foi recuperada a configuração base do Docker Compose, recriando apenas o serviço da API -> docker compose up -d --force-recreate api

5. Validação -> 

docker compose ps ->
NAME                       IMAGE                   COMMAND                  SERVICE   CREATED          STATUS                    PORTS
natixis-integrador-api-1   natixis-support:local   "python -m uvicorn a…"   api       20 seconds ago   Up 19 seconds (healthy)   127.0.0.1:18080->8000/tcp

curl.exe http://127.0.0.1:18080/health -> {"status":"ok","service":"support-api-integrador","version":"1.0"}
O contador de visitas foi preservado -> curl.exe http://127.0.0.1:18080/visits -> {"visits":1}

## E05 - Git (3 valores)
Branch, hashes de commits, merge e tag v1.0.0:

Branch de trabalho -> fix/health-info
Branch principal -> main

Commits->
1. b8c4a77 – feat: ambiente integrador funcional
2. 6eec30b – fix: acrescentar identificacao no health

Alterações ->
Adicionado o campo "team": "support" à resposta do endpoint /health no ficheiro app.py
Atualizado o teste automático em tests/test_app.py para validar a existência do campo "team"

merge foi um sucesso
git merge fix/health-info ->
Updating b8c4a77..6eec30b
Fast-forward
 app.py            | 3 ++-
 tests/test_app.py | 1 +
 2 files changed, 3 insertions(+), 1 deletion(-)

git tag -n -> v1.0.0          Release integrador 1.0.0

## E06 - Jenkins SUCCESS (4 valores)
URL/numero do build, etapas e identificador da imagem construida:

http://127.0.0.1:8080/job/TP_Integrador_Kit_Formandos/6

Resultado -> Sucess

Etapas:
Checkout SCM -> Checkout -> Tests -> Docker Build
Imagem -> natixis-support:ci-6
ID de imagem -> sha256:06f98051720df385117c81903c2e4dad0c275eaec95a510bfbaa592495a6bfe6

## E07 - Jenkins FAILURE e recuperacao (2 valores)
Build FAILURE, etapa que falhou e excerto relevante do log; build SUCCESS apos correcao:

Erro na fase de testes confirmado ->
=========================== short test summary info ============================
FAILED tests/test_app.py::test_health - AssertionError: assert 'ok' == 'offline'
  
  - offline
  + ok
1 failed, 1 passed, 1 warning in 0.42s
script returned exit code 1

url do erro -> http://127.0.0.1:8080/job/TP_Integrador_Kit_Formandos/7

Sucesso novamente ->

Successfully built 06f98051720d
Successfully tagged natixis-support:ci-8

url do sucesso -> http://127.0.0.1:8080/job/TP_Integrador_Kit_Formandos/8


## Verificacao final
[CONFIRMADO] Dockerfile [CONFIRMADO] compose.yaml [CONFIRMADO] app.py [CONFIRMADO] tests/ [CONFIRMADO] Jenkinsfile
Everything up-to-date no gitHub
[CONFIRMADO] Historico Git [CONFIRMADO] Tag v1.0.0 [CONFIRMADO] Evidencias E01-E07