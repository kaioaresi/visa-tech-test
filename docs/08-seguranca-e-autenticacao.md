# Seguranca e Autenticacao

## Modelo atual

```text
Trino Web UI:
  OAuth2/OIDC com Keycloak.

Trino acesso tecnico:
  PASSWORD auth sobre HTTPS para o usuario metabase.

Metabase:
  Login local.

Keycloak:
  IdP OIDC do Trino.
```

## Por que o Trino usa HTTPS

O OAuth2 do Trino requer uma configuracao segura. No lab, o Trino publica:

```text
https://localhost:8443/ui/
```

O certificado e autoassinado e fica em:

```text
trino/certs/trino.pem
```

Em producao, substitua por certificado valido e use dominio real.

## Por que existe PASSWORD auth no Trino

O login humano usa Keycloak, mas o Metabase OSS nao consegue fazer um fluxo OIDC
interativo contra o Trino como usuario final.

Para manter o Metabase funcional:

```text
Trino aceita oauth2,PASSWORD.
Usuarios humanos usam oauth2.
Metabase usa PASSWORD com service user.
```

Arquivo:

```text
trino/etc/password-authenticator.properties
```

Conteudo:

```properties
password-authenticator.name=file
file.password-file=/etc/trino/password.db
```

Usuario:

```text
metabase / metabase1
```

## Por que oauth2-proxy foi removido

O `oauth2-proxy` protegeria o Trino como reverse proxy, mas o Trino ja possui
OAuth2 nativo. Com OAuth2 nativo:

```text
Trino conhece o usuario autenticado.
Web UI usa fluxo oficial do Trino.
CLI/JDBC podem usar os mecanismos do Trino.
Menos uma camada operacional.
```

## Limitacao do Metabase OSS

A imagem atual nao habilita:

```text
sso_oidc
sso_saml
```

Por isso, o login do Metabase permanece local. Para SSO real no Metabase, e
necessaria uma edicao/licenca que habilite OIDC ou SAML.

## Pontos que mudariam em producao

```text
- trocar start-dev do Keycloak por configuracao produtiva;
- usar banco externo persistente para Keycloak;
- usar certificado TLS confiavel;
- remover segredos hardcoded do Compose;
- usar dominios reais;
- criar politicas de acesso no Trino;
- trocar password auth tecnico por mecanismo corporativo quando aplicavel.
```
