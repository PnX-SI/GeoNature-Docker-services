# Configurer un reverse proxy externe

Cette section a pour but de vous aider à configurer un reverse proxy externe pour votre installation de GeoNature. Cela
arrive sur les serveurs web où plusieurs services cohabitent (GeoNature et une autre application), ou ceux où plusieurs
instances de GeoNatures sont présentes.

## Configuration commune

Pour la suite nous allons partir de la supposition que vous avez trois applications à servir.

- `app` une de vos application qui n'a rien à voir avec GeoNature qui doit être servie sur `app.example.com`
- `gds1` une stack GeoNature, qui doit être servie sur `gds1.example.com`
- `gds2` une seconde stack de GeoNature, qui doit être servie sur `gds2.example.com`

Si vous avez plusieurs autres applications, ou une seule instance de GeoNature, vous pouvez utiliser la même logique et
l'adapter à votre cas.

- Utiliser Traefik en HTTP sur un port custom (on prendra pour la suite gds1 sur 8091 et gds2 sur 8092) en modifiant
  dans chaque stack la variable `TRAEFIK_HTTP_PORT`
- `COMPOSE_FILE` ne doit pas contenir `docker-compose.traefik-https.yml`
- Changer les variables `GEONATURE_BACKEND_PORT` et `GEONATURE_FRONTEND_PORT` vers 443 (dans notre exemple 80 en http)
- Définissez `BASE_PROTOCOL=https` (ou `http` si votre reverse proxy ne gère pas l’HTTPS) et `BASE_PORT=` (vide,
  sauf si port exotique différent de 80 en http ou 443 en https)
- Assurez vous que `GEONATURE_BACKEND_PREFIX`, `GEONATURE_FRONTEND_PREFIX` et `USERSHUB_PREFIX` vous convienne
- Modfier votre host : `BASE_HOST="gds1.example.org"`

Si vous avez plusieurs stacks GeoNature:
- Configurer chaque stack comme énoncé précédemment, avec différent valeur de port pour la variable `TRAEFIK_HTTP_PORT`
- S'assurer que le nom du dossier où se trouve chaque stack est différent ou que `COMPOSE_PROJECT_NAME` est bien 
  différent pour chaque stack.

Pour la suite, nous rentrons dans le detail de quelques proxies connus. La version proposé est en http mais facilement
transposable pour du https. Si jamais votre proxy est déployé dans un docker, vous pouvez remplacer les usages de `localhost` par `host.docker.internal`

## Nginx

Dans votre fichier de configuration ajouter les lignes suivantes (à adapter à votre contexte):

```
upstream gds1 { server localhost:8091; }
upstream gds2 { server localhost:8092; }

# VOS CONFIGURATIONS
# ----

server {
    listen 80;
    server_name gds1.example.org;
    location / { proxy_pass http://gds1; }
}

server {
    listen 80;
    server_name gds2.example.org;
    location / { proxy_pass http://gds2; }
}
```

Vous pourrez ensuite accéder à vos instances de GeoNature sur `gds1.example.org` et `gds2.example.org`.

## Apache

Dans votre fichier de configuration ajouter les lignes suivantes (à adapter à votre contexte):

```
# VOS CONFIGURATIONS
# ----
<VirtualHost *:80>
    ServerName gds1.example.org
    ProxyPass        / http://localhost:8091/
    ProxyPassReverse / http://localhost:8091/
</VirtualHost>

<VirtualHost *:80>
    ServerName gds2.example.org
    ProxyPass        / http://localhost:8092/
    ProxyPassReverse / http://localhost:8092/
</VirtualHost>
```

Vous pourrez ensuite accéder à vos instances de GeoNature sur `gds1.example.org` et `gds2.example.org`.

## Traefik

Un Traefik « global » peut servir de reverse proxy devant les Traefik des différentes stacks. Il fonctionne alors
exactement comme Nginx ou Apache : il redirige chaque domaine vers le port hôte de la stack correspondante.

Pour cela, on le lance en `network_mode: host` : il accède ainsi directement aux ports publiés sur l'hôte via
`localhost`. 

Exemple de `docker-compose.yml` pour le Traefik global :

```yaml
services:
  traefik:
    image: traefik:v3.6
    restart: unless-stopped
    network_mode: host
    command:
      - --log.level=INFO
      - --accesslog=true
      - --providers.file.filename=/etc/traefik/dynamic.yml
      - --entrypoints.web.address=:80
    ports:
      - "80:80"
    configs:
      - source: traefik_dynamic
        target: /etc/traefik/dynamic.yml

configs:
  traefik_dynamic:
    content: |
      http:
        routers:
          gds1:
            rule: Host(`gds1.example.org`)
            service: gds1
          gds2:
            rule: Host(`gds2.example.org`)
            service: gds2
          app:
            rule: Host(`app.example.com`)
            service: app
        services:
          gds1:
            loadBalancer:
              servers:
                - url: http://localhost:8091/
          gds2:
            loadBalancer:
              servers:
                - url: http://localhost:8092/
          app:
            loadBalancer:
              servers:
                - url: http://localhost:8080/
```

Remarques :

- Le mode `host` n'est pas disponible avec Docker Desktop (macOS, Windows). Sur ces environnements, utilisez un réseau
  Docker partagé ou `host.docker.internal`.