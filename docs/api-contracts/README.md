# Contrats REST provisoires — à valider à deux

Ces routes sont des propositions documentaires, **aucune n'est actuellement implémentée**. Ne pas écrire de client Feign avant accord sur les exemples, erreurs et identifiants. Les routes Gateway ne réécrivent pas les chemins métier. Les services s'appelleront directement via la résolution Eureka, pas en rebouclant par Gateway.

## Conventions proposées

HTTP/JSON ; identifiants UUID ; instants échangés en ISO 8601 UTC avec suffixe `Z` ; heures d'ouverture en heure locale dans la zone IANA de l'agence. Montants en MAD, décimaux sans flottants binaires dans Java (`BigDecimal`). À confirmer : représentation des décimales JSON et convention de pagination. Erreurs `application/problem+json` : `400` entrée invalide, `404` absence, `409` conflit d'état/de réservation/de clé. `401/403` quand la sécurité sera activée. Sur les mutations retentables, documenter `Idempotency-Key` : même clé et contenu identique → même opération ; même clé et contenu différent → conflit.

## Booking → Fleet : données de catalogue

| Méthode et route proposée | Données principales | Frontière |
|---|---|---|
| `GET /api/v1/fleet/vehicles/{vehicleId}` | `vehicleId`, `agencyId`, `categoryId`, équipement, statut de catalogue | Fleet ne garantit pas la disponibilité pour des dates |
| `GET /api/v1/fleet/vehicles?agencyId=…&categoryId=…` | Liste filtrée/paginée de candidats ; dates traitées par Booking avant validation | Catalogue Fleet, disponibilité Booking |
| `GET /api/v1/fleet/agencies/{agencyId}/opening-hours` | Fuseau, horaires réguliers et exceptions applicables | Booking compare les rendez-vous et les périodes |
| `GET /api/v1/fleet/vehicles/{vehicleId}/rate?pickupAt=…&returnAt=…` | Règle applicable, référence/version de tarif, montant par tranche, devise | Booking calcule le devis et conserve les conditions acceptées |

Exemple de réponse de tarif proposé : `{"rateId":"1afb4413-463a-492d-92a4-9f6dbf76aba0","rateVersion":1,"unitAmount":"340.00","currency":"MAD","billingUnit":"DAY_24_HOURS"}`.

## Booking → Payment : opérations financières

| Méthode et route proposée | Données principales | Statuts HTTP à valider |
|---|---|---|
| `POST /api/v1/payment/sessions` | Clé d'idempotence, réservation, montant/devise attendus → identifiant de paiement, statut, URL prestataire si applicable | `201`, `400`, `409` |
| `GET /api/v1/payment/payments/{paymentId}` | Référence, résultat vérifié, montant, devise ; Booking vérifie son état et l'expiration | `200`, `404` |
| `POST /api/v1/payment/payments/{paymentId}/refunds` | Clé d'idempotence, référence de décision Booking, montant/devise et motif → identifiant et état de remboursement | `202`, `400`, `404`, `409` |
| `GET /api/v1/payment/payments/{paymentId}/refunds/{refundId}` | Statut de remboursement indépendant | `200`, `404` |

Exemple proposé pour créer une session : `{"bookingId":"ad8447af-01e5-4e55-9681-07ee8331a5d7","amount":"680.00","currency":"MAD"}`. Une réponse du prestataire ne confirme jamais directement le dossier Booking. Même en cas de timeout, ne pas doubler une opération financière ; réconcilier son état avant de retenter.

## À décider avant codage

Valider UUID, montants, structure d'erreur, statuts, validité du devis et ordonnancement des opérations. Fixer quand Booking relit l'état Payment (sondage/réconciliation en REST pour l'approche initiale) et le comportement après perte de réponse. La stratégie durable de reprise n'est pas validée. Les futurs contrats internes devront être autorisés explicitement ; ne pas les exposer à des clients externes sans contrôle de sécurité.
