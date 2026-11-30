# Rapport — Phase 0

## Livrables

Un parent Maven et six modules exécutables sous `backend/` ; six points d'entrée Spring Boot ; configurations locales et `config-repo/` ; trois bases H2 et profils `local` / `integrated` ; diagramme Draw.io éditable ; règles de gestion, contrats provisoires, guides A/B, procédure GitHub et script de vérification technique. Aucune classe métier, donnée de démonstration, migration ou table métier.

## Versions et dépendances

| Élément | Choix |
|---|---|
| Java / Maven utilisés | Temurin 21.0.13.1 et Maven 3.10.1 |
| Spring | Boot 4.0.10, BOM Cloud 2025.1.5 |
| Services métier | Web MVC, Data JPA/Hibernate 7.2.25.Final, H2 2.4.240 et console locale, Validation, Lombok, ModelMapper 3.2.8, Springdoc 3.0.3, Eureka Client, Config Client, Actuator et starter de test |
| Booking | OpenFeign, LoadBalancer, CircuitBreaker Resilience4j, WireMock autonome 3.13.2 en scope test |
| Payment | CircuitBreaker Resilience4j, pas de Feign sans besoin sortant défini |
| Services techniques | Eureka Server, Config Server natif, Gateway WebFlux avec LoadBalancer et CircuitBreaker réactif ; Actuator et starter de test |
| Écart volontaire | JUnit Jupiter 6 est géré par Spring Boot 4, puisque Spring Framework 7 exige Jupiter 6 pour son extension de test. Mockito est disponible, aucun test métier n'est généré. |

Les dépendances gérées par Boot/Cloud ne sont pas repinnées par service. Voir [README](../../README.md) pour les sources de compatibilité et les commandes individuelles.

## Résultats

- Compilation : `mvn -B -ntp clean verify` → **BUILD SUCCESS**, les six JAR exécutables ont été créés. Chaque POM de service a aussi passé mvn -f backend/<service>/pom.xml verify séparément. Aucune suite métier n'a été exécutée.
- Démarrage autonome : Fleet (8081), Booking (8082), Payment (8083) → tous ont répondu `UP`, consoles H2 disponibles et trois URL JDBC distinctes.
- Démarrage intégré : Discovery (8761), Config (8888), Fleet, Booking, Payment et Gateway (8080) → tous ont répondu `UP`. Config a servi les trois URL H2. Eureka a enregistré Fleet, Booking, Payment et Gateway en `UP`.
- Gateway : le profil normal répond `404` à la route technique ; avec `local-smoke`, les trois sondes ont atteint leurs services via `lb://` et répondu `UP`. Aucun contrôleur métier n'a été utilisé.
- Diagramme : XML vérifié (identifiants uniques, liens attachés), rendu contrôlé avec un aperçu local. Le fichier source reste éditable.
- Débogage : le test avant implémentation a échoué comme attendu faute de JAR. Aucun incident bloquant n'a été observé sur la campagne complète après compilation. Les journaux reproductibles restent ignorés par Git dans `.local/smoke/`.

## À faire ensuite

Suivre [la procédure GitHub](publication-github.md) pour définir `master` par défaut, inviter B et créer les branches. Valider les contrats ensemble, puis démarrer le modèle Booking à la main. Sécurité, flux réels de paiement et recette durable du cahier ne sont pas validés par cette phase.
