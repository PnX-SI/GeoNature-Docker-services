
# <a name="dev-faq"></a> FAQ de développement

## Je ne trouve pas la branche que je cherche dans GeoNature et mes sous-modules

Pour gagner de l'espace, nous faisons un copy shallow de nos sous-modules (récupération seulement du dernier commit).
Pour avoir accès au reste de l'historique, vous pouvez vous déplacer dans le module en question avec `cd GeoNature-images/GeoNature` puis
executer les commandes :

```
git fetch --unshallow
git config remote.origin.fetch "+refs/heads/*:refs/remotes/origin/*"
git fetch origin 
```

## J'ai une question, à qui puis-je la poser ?

Selon la nature de votre problème, vous pouvez créer une issue sur ce dépôt GitHub ou nous contacter [sur Element](https://matrix.to/#/#geonature:matrix.org)
