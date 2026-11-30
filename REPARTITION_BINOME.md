# Répartition définitive

| Responsable | Propriété et livrables |
|---|---|
| A — toi | Booking, Payment, communications REST/OpenFeign de Booking, Eureka/Config/Gateway, sécurité ultérieure, tests d'intégration globaux |
| B — ton ami | Fleet : agences, horaires, véhicules, catégories, équipements, tarifs et filtres catalogue ; modèles, API, validation et tests Fleet |

Booking possède l'écriture des créneaux, y compris les blocages de maintenance ; Fleet ne bloque pas de dates et ne confirme pas de réservation. Booking prend les décisions de confirmation/annulation et de remboursement issues des règles de réservation ; Payment vérifie les montants et devises auprès du prestataire, et exécute et suit les opérations financières. Les équipes valident les contrats de ces frontières ensemble.

En mode autonome, A ne dépend pas du Fleet réel pour développer Booking et B ne dépend pas de Booking ou de Payment. Les stubs et tests métier seront écrits manuellement après accord sur les contrats. Le binôme ne partage ni entités JPA ni bases. Les Pull Requests visent `develop`, puis une version validée est intégrée à `master`.

| Période indicative | A | B |
|---|---|---|
| Phase 0 | Valider le socle et préparer le dépôt | Lire le guide Fleet, valider le contrat catalogue |
| Semaine 1 | Premier passage Booking : modèle, devis puis blocage | Modélisation et catalogue REST |
| Semaine 2 | Premier passage Payment : session, vérification et remboursement | Horaires, tarifs, filtres, tests et documentation |
| Semaine 3 | OpenFeign, intégration et résilience | Revue du contrat Fleet réellement exposé |
| Ensuite | Sécurité, tests avancés, formation personnelle | Intégration Fleet et règles de son périmètre seulement |
