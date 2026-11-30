# Règles de gestion et limites du socle

Référence fonctionnelle : *Cahier des charges — Location de voitures en microservices*, v1.0, document fourni au binôme. Cette page est un aide-mémoire, pas une implémentation. MVP : véhicule précis, départ et retour dans la même agence, MAD, prestataire en mode test ; caution par préautorisation, assurances optionnelles et aller simple en V2.

| Règle | Résumé à valider et tester en phase métier | Propriétaire |
|---|---|---|
| DIS-01 / 02 | Départ futur, retour après le départ, rendez-vous dans les horaires. Instants en UTC, affichage local. Intervalle demi-ouvert incluant la préparation après le retour. | Booking ; Fleet fournit horaires et zone |
| DIS-03 / 04 | Contrôle et prise du créneau atomiques ; un seul chevauchement accepté. Blocage de 15 minutes, réutilisable après expiration même sans tâche de fond. | Booking |
| DIS-05 / 06 | Même clé + même demande : dossier initial ; réutilisation pour un autre contenu refusée. Après deux heures de grâce, l'agent peut déclarer un no-show. | Booking |
| PAY-01 / 02 | Devis détaillé, renouvelé si expiré ; conserver les conditions acceptées. Arrondir à la tranche supérieure de 24 h. | Booking ; Fleet fournit les tarifs |
| PAY-03 | Vérifier référence, montant, devise auprès du prestataire. | Payment |
| PAY-04 | Confirmer seulement si le blocage est encore valide à la décision ; rembourser intégralement un paiement tardif ou reçu pour un dossier annulé. | Booking décide, Payment exécute |
| PAY-05 / 06 | Annulation client avant départ : remboursement intégral à partir de 24 h du départ ; à moins de 24 h, montant conservé. Faute agence : remboursement intégral. Créneau libéré ; statut de remboursement indépendant et reprise avec même référence. | Booking décide, Payment exécute |
| LOC-01 / 04 / 05 | Permission agent, départ et retour réels, permis, kilométrage, carburant, dommages, préparation à partir du retour réel et frais validés selon les conditions acceptées. | Booking pour planning et calcul ; Payment pour exécution du solde, si retenu |
| LOC-02 / 03 / 06 | Retard, remplacement, maintenance et panne : contrôler les créneaux, signaler les dossiers affectés et gérer les remplacements de façon atomique. | Booking ; Fleet reste propriétaire du catalogue |

## Points non couverts par le setup

- Le cahier propose PostgreSQL, RabbitMQ, Docker Compose et des événements. La phase 0 utilise H2 en mémoire et REST ; pas de broker, pas de Docker obligatoire. La recette de reprise après crash/outbox n'est donc pas démontrée. Une solution durable et idempotente devra être validée avant de déclarer cette recette satisfaite.
- Les garanties de chevauchement et de course paiement/annulation seront à tester avec concurrence réelle et une base représentative. H2 seul ne suffit pas à valider les garanties de la cible.
- Keycloak plus tard. Les rôles ne suffisent pas : les autorisations métier de propriété du dossier et de rattachement de l'agent à l'agence devront être contrôlées dans l'API.
