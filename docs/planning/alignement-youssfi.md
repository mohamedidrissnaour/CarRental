# Alignement sur le dépôt de Mohamed Youssfi

**Objectif :** reprendre l'organisation du dépôt pédagogique sans remplacer le code métier ou les conventions de ports de CarRental.

**Décisions :** modules à la racine ; fichiers .properties dans les six modules et dans config-repo ; découverte Eureka explicitement active en mode intégré et inactive en mode local. Le mode native reste utilisable sans Git distant ; un profil Git distinct donne accès au même arbre de configuration à partir d'un dépôt versionné choisi par l'équipe. Le mode intégré conserve ses routes Gateway explicites et son import obligatoire de configuration.

## Mise en œuvre et vérification

1. Vérifier les chemins existants et faire échouer un contrôle de la nouvelle convention avant modification.
2. Déplacer les six modules, adapter le POM parent, les chemins de démarrage et le script de vérification.
3. Convertir les fichiers YAML en propriétés sans perdre les valeurs ; expliciter l'enregistrement et la consultation d'Eureka côté clients intégrés. Prévoir le profil Git du serveur sans dépendance externe par défaut.
4. Vérifier la compilation, les modes local et intégré, le routage Gateway et la lecture Git avec une copie locale versionnée.
5. Mettre à jour les guides ; publier sur develop après validation et accord.

## Résultats

- Les six modules sont à la racine. Le POM parent les agrège, aucun YAML ne reste dans les ressources ou dans config-repo, et les six classes Java de démarrage sont inchangées.
- Compilation Maven et campagne de démarrage complète réussies : trois services autonomes, six services intégrés, quatre clients Eureka, trois requêtes Gateway et routes de sonde désactivées hors du profil de test.
- Le serveur Config est vérifié depuis son propre module en mode native. Le mode Git a renvoyé la configuration d'un dépôt local de test ainsi que le SHA exact du commit servi.
- Branche cible : develop. La branche master reste inchangée.
