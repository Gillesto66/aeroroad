# AeroRoad - Application Mobile de Comparaison de Distances

Une application Flutter cross-platform comparant distances orthodromique (vol d'oiseau) et routière.

Au démarrage l'utilisateur voit une page d'accueil (landing) décrivant l'application avec deux boutons centraux « Se connecter » et « S'inscrire », ainsi qu'un lien « Nous soutenir » en haut à droite. L'écran d'authentification suivant impose les champs et propose un œil pour révéler le mot de passe.

## ✅ Statut d'Implémentation

### Fonctionnalités Implémentées

**Authentification**
- ✅ Écran de connexion/inscription (`lib/screens/auth_screen.dart`)
- ✅ Flux d'authentification intégré (signup/signin via Supabase)
- ✅ Déconnexion depuis la page d'accueil
- ✅ Logs en français pour tracer les actions

**Cartographie & Sélection**
- ✅ Carte interactive OpenStreetMap (`flutter_map`)
- ✅ Marqueurs interactifs (point A bleu, point B rouge)
- ✅ Sélection par tap sur la carte
- ✅ Recherche d'adresses via Nominatim (`GeocodingService`)

**Calculs de Distance**
- ✅ Calcul Haversine local (distance orthodromique)
- ✅ Appel API OpenRouteService (distance routière)
- ✅ Affichage comparatif des résultats

**Historique & Stockage**
- ✅ Historique local via `SharedPreferences` (fallback)
- ✅ Intégration Supabase pour stockage persistant
- ✅ Limite de 10 dernières entrées
- ✅ Écran d'historique

**Configuration**
- ✅ Chargement des variables d'environnement depuis `.env`
- ✅ Gestion des clés API dynamiques
- ✅ Logs de diagnostic en français

## Fonctionnalités & Technologies (résumé)

- **Fonctionnalités clés :**
  - Authentification email/mot de passe (Supabase) avec fallback local
  - Carte interactive OpenStreetMap pour sélectionner des points A/B
  - Calcul local Haversine (distance orthodromique)
  - Calcul de distance routière via OpenRouteService (proxy conseillé sur le web)
  - Historique des comparaisons (local + Supabase)
  - Partage d'une comparaison via ID (table `shares`)
  - Recherche d'adresses (Nominatim)

- **Technologies & bibliothèques :**
  - Frontend : Flutter
  - Cartographie : `flutter_map`, `latlong2`
  - Géolocalisation : `geolocator`, `permission_handler`
  - Backend/auth : `supabase_flutter` (Postgres + Auth)
  - Routage : OpenRouteService (HTTP)
  - Stockage local : `shared_preferences`
  - Environnement : `flutter_dotenv` pour `.env`
  - Utilitaires : `http`, `uuid`

## Parcours utilisateurs (flux principaux)

1. Inscription / Connexion
  - L'utilisateur s'inscrit via email/mot de passe ou se connecte.
  - Après connexion, l'app initialise les services (Supabase, géolocalisation).

2. Sélection de points
  - Sur l'écran principal, l'utilisateur choisit `Point A` et `Point B` soit en tapant
    une adresse dans la barre de recherche, soit en appuyant directement sur la carte.
  - Un mode de sélection permet de basculer entre affecter la prochaine sélection à A ou B.

3. Calcul & comparaison
  - L'app calcule immédiatement la distance orthodromique (Haversine) localement.
  - Elle tente d'appeler OpenRouteService pour obtenir la distance routière (mobile : OK; web : CORS → proxy recommandé).
  - Les résultats sont affichés sur la page de comparaison avec indice de détour.

4. Archivage
  - La comparaison est sauvegardée dans l'historique local et, si configuré, sur Supabase (`history`).
  - L'utilisateur peut consulter son historique (cartes détaillées) depuis le menu.

5. Partage
  - Depuis l'écran de comparaison, l'utilisateur peut partager la comparaison en indiquant un email destinataire.
  - L'app crée une entrée dans `shares` et génère un `shareId` / lien consultable.
  - Le destinataire peut consulter ses partages via l'écran **Mes partages**.


### À Implémenter

- Intégration `share_plus` pour partage natif
- Trimming automatique de l'historique côté serveur (SQL trigger)
- Tests unitaires
- Animations / transitions entre écrans
- Permissions natif Android/iOS (manifest, info.plist)
- Compilation web/desktop (si souhaité)

## 🚀 Configuration & Démarrage

### 1. Clés API

Le fichier `.env` à la racine doit contenir :

```
SUPABASE_URL = votre_lien
SUPABASE_ANON_KEY = votre_cle_supabase
OPEN_ROUTE_SERVICE_API_KEY = votre_cle_openrouteservice
```

Où obtenir :
- **Supabase** : https://app.supabase.com → Project Settings → API
- **OpenRouteService** : https://openrouteservice.org/dev → Dashboard → API Keys

### 2. Installation & Démarrage

```bash
# Installer les dépendances
flutter pub get

# Vérifier qu'il n'y a pas d'erreurs
flutter analyze

# Lancer sur Chrome
flutter run -d chrome

# Ou sur appareil/émulateur Android
flutter run
```

### 3. Flux de l'Application

1. **Démarrage** → Chargement `.env` + initialisation Supabase
2. **Auth Screen** → Inscription/Connexion
3. **Home Screen** → Sélection de points sur la carte
4. **Calcul** → Frappe du bouton "Calculer distances"
5. **Comparison Screen** → Affichage des résultats
6. **Share** → Partage formaté ou accès à l'historique

## 📊 Structure du Projet

```
aeroroad/
├── lib/
│   ├── main.dart                 # Entrée, routing, init Supabase + .env
│   ├── config/
│   │   ├── api_keys.dart         # Charge OPEN_ROUTE_SERVICE_API_KEY depuis .env
│   │   └── supabase_config.dart  # Charge SUPABASE_URL/ANON_KEY depuis .env
│   ├── models/
│   │   ├── location_point.dart   # Point sur la carte (lat, lng, label)
│   │   ├── distance_result.dart  # Résultats (orthodromique + routière)
│   │   └── history_entry.dart    # Entrée d'historique
│   ├── services/
│   │   ├── geolocation_service.dart  # GPS + permissions
│   │   ├── haversine_service.dart    # Calcul distance vol d'oiseau
│   │   ├── routing_service.dart      # Appel OpenRouteService
│   │   ├── supabase_service.dart     # Auth + historique (Supabase + fallback)
│   │   └── geocoding_service.dart    # Recherche adresses (Nominatim)
│   ├── screens/
│   │   ├── auth_screen.dart      # Signup/Signin
│   │   ├── home_screen.dart      # Sélection de points + calcul
│   │   ├── comparison_screen.dart # Affichage résultats
│   │   ├── history_screen.dart   # Liste 10 derniers calculs
│   │   └── share_screen.dart     # Interface partage
│   ├── widgets/
│   │   ├── map_widget.dart       # Carte interactive
│   │   ├── distance_card.dart    # Card affichant un résultat
│   │   └── search_bar_widget.dart # Recherche adresses
│   └── utils/
│       ├── constants.dart        # HISTORY_LIMIT = 10
│       └── validators.dart       # Validation coords GPS
├── assets/
│   └── images/                   # Logos/icônes
├── .env                          # Variables d'environnement
├── pubspec.yaml                  # Dépendances
├── database_schema.sql           # Schéma Supabase
└── README.md                     # Ce fichier
```

## 🔐 Initialiser la Base de Données (Supabase)

Après avoir créé votre projet sur https://app.supabase.com, vous devez créer les tables
manuellement. Ouvrez le **SQL Editor** dans le dashboard et copiez-collez le contenu de
`database_schema.sql` (ou exécutez les requêtes ci-dessous) puis cliquez sur Run.

Une autre option est d'utiliser le [CLI Supabase](https://supabase.com/docs/guides/cli) pour
appliquer ce schéma via `supabase db push`.

## Désactiver la confirmation par e‑mail (MVP)

Pour un prototype ou un MVP local, il est fréquent de vouloir autoriser une connexion
immédiate après inscription sans exiger la confirmation par e‑mail. Attention : cela
réduit la sécurité et ne devrait être fait qu'en développement ou pour un MVP.

Étapes (via le dashboard Supabase) :

1. Ouvrez https://app.supabase.com et sélectionnez votre projet.
2. Dans le menu latéral, allez à **Authentication** → **Settings**.
3. Cherchez l'option liée aux confirmations d'e‑mail (libellé variable selon la version,
   p.ex. « Enable email confirmations » ou « Require email confirmation ») et désactivez‑la
   ou activez l'option « Auto-confirm new users » si présente.
4. Sauvegardez les paramètres.

Après ce changement, les nouveaux utilisateurs pourront se connecter immédiatement
après `signUp()` sans avoir à confirmer leur adresse e‑mail.

Alternative (confirmation ponctuelle d'un utilisateur existant — DEV uniquement) :

Si vous ne souhaitez pas changer les paramètres globaux, vous pouvez confirmer un
utilisateur existant côté serveur via l'API d'administration. Exemple (à exécuter
depuis un serveur ou en local en gardant la `SERVICE_ROLE_KEY` secrète) :

```bash
curl -X PUT "https://<SUPABASE_URL>/auth/v1/admin/users/<USER_ID>" \
  -H "apikey: <SERVICE_ROLE_KEY>" \
  -H "Authorization: Bearer <SERVICE_ROLE_KEY>" \
  -H "Content-Type: application/json" \
  -d '{"email_confirmed_at":"2026-02-26T00:00:00Z"}'
```

Remarques :
- **NE JAMAIS** embarquer la `SERVICE_ROLE_KEY` dans une application cliente (.env côté
  client/ordinateur utilisateur). La clé de rôle serveur donne des droits élevés.
- Cette approche est acceptable pour le dev/MVP mais pas recommandée en production.

Après avoir appliqué l'une de ces options, relancez l'application et recréez/testez
l'inscription pour vérifier que l'auto-login fonctionne comme attendu.

## Permissions de localisation (Android / iOS / Web)

Pour que l'application puisse afficher et centrer la carte sur la position de l'utilisateur
vous devez ajouter les permissions natives et demander la permission à l'exécution.

Android (ajoutez dans `android/app/src/main/AndroidManifest.xml` à l'intérieur de `<manifest>`):

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

iOS (ajoutez dans `ios/Runner/Info.plist`):

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>Nous utilisons votre position pour centrer la carte et calculer des itinéraires.</string>
```

Web / CORS :
- Si vous exécutez l'application sur le web, certains services externes (p.ex. OpenRouteService)
  peuvent bloquer les requêtes cross-origin (CORS). Dans ce cas :
  - utilisez le projet sur un appareil mobile/émulateur pour les appels ORS, ou
  - fournissez un petit proxy côté serveur qui relaie les requêtes ORS (en gardant votre clé secrète côté serveur), ou
  - exécutez avec une extension/antivirus qui n'interfère pas (voir log : Kaspersky peut injecter un script et casser fetch).

Les logs d'erreur typiques quand ORS échoue sur web sont `ClientException: Failed to fetch` —
le code contient désormais un catch et affichera un message utilisateur si la distance routière
ne peut pas être récupérée.

## 🔐 Schéma Base de Données (Supabase)

Exécuter les requêtes SQL depuis la console Supabase :

```sql
-- Table profiles
create table if not exists profiles (
  id uuid primary key default gen_random_uuid(),
  username text,
  email text not null unique,
  created_at timestamptz default now()
);

-- Table history
create table if not exists history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references profiles(id),
  label text,
  lat_a double precision,
  lng_a double precision,
  lat_b double precision,
  lng_b double precision,
  dist_linear double precision,
  dist_road double precision,
  created_at timestamptz default now()
);

-- Table shares
create table if not exists shares (
  id uuid primary key default gen_random_uuid(),
  sender_id uuid references profiles(id),
  receiver_email text,
  distance_data_json jsonb,
  shared_at timestamptz default now()
);
```

## 🛠 Dépendances Principales

```yaml
flutter_map: ^6.0.0          # Carte OpenStreetMap
latlong2: ^0.9.0             # Coordonnées GPS
geolocator: ^10.0.0          # Géolocalisation
permission_handler: ^11.0.0  # Permissions natives
supabase_flutter: ^2.0.0     # Backend Supabase
http: ^1.1.0                 # Requêtes HTTP
shared_preferences: ^2.2.0   # Stockage local
flutter_dotenv: ^5.0.0       # Chargement .env
```

## 📝 Logs en Console (French)

L'application log en français pour faciliter le debug :

```
════════════════════════════════════════════════════════════════════════════════
AeroRoad: démarrage de l'application...
════════════════════════════════════════════════════════════════════════════════
⚙️ Chargement de la configuration (.env)...
✓ Fichier .env chargé.
Initialisation des services Supabase...
✓ Services Supabase initialisés.
════════════════════════════════════════════════════════════════════════════════
Lancement de l'interface...
════════════════════════════════════════════════════════════════════════════════

Auth: tentative de signin pour user@example.com
Auth: signin réussi pour user@example.com.

Sélection: Point A = Paris, France
Sélection: Point B = Lyon, France
Calcul: distance orthodromique et routière de Point A vers Point B
Calcul: distance orthodromique = 348.34 km
Calcul: distance routière = 465.40 km

Historique: entrée sauvegardée localement (user=example-user-id).
```

## 🌐 OpenRouteService & CORS (Web)

**Problème**: Sur **web**, OpenRouteService rejette les requêtes cross-origin (CORS).
Vous verrez une erreur :

```
Access to fetch at 'https://api.openrouteservice.org/v2/directions/driving-car'
from origin 'http://localhost:63910' has been blocked by CORS policy
```

**Solutions** (choisissez une) :

**Option 1 : Utiliser l'app mobile (recommandé pour le MVP)**
- Compilez pour Android : `flutter run -d device-id` ou utilise un émulateur.
- Compilez pour iOS si vous avez xcode.
- Les requêtes HTTP natives n'ont pas de limitation CORS mobile.

**Option 2 : Proxy côté serveur (production)**
- Créez un simple proxy en Node.js ou Dart qui relaie les requêtes vers OpenRouteService.
- Stockez la clé secrète côté serveur, jamais côté client.

**Option 3 : Désactiver la distance routière sur web (MVP/test)**
- Le code actuellement retourne `null` pour ORS sur web et affiche un message.
- La distance **orthodromique** (Haversine) fonctionne toujours en local.

### Exemple Proxy Node.js Simple (pour web CORS)

Fichier `proxy.js` :

```javascript
const express = require('express');
const cors = require('cors');
const https = require('https');
const app = express();

const ORS_KEY = process.env.OPEN_ROUTE_SERVICE_API_KEY;

app.use(cors());
app.use(express.json());

app.post('/api/route', (req, res) => {
  const { coordinates } = req.body;
  const orsUrl = 'https://api.openrouteservice.org/v2/directions/driving-car';

  const options = {
    method: 'POST',
    headers: {
      'Authorization': ORS_KEY,
      'Content-Type': 'application/json'
    }
  };

  const proxyReq = https.request(orsUrl, options, (proxyRes) => {
    let data = '';
    proxyRes.on('data', (chunk) => data += chunk);
    proxyRes.on('end', () => {
      res.status(proxyRes.statusCode).send(data);
    });
  });

  proxyReq.on('error', (err) => res.status(500).json({ error: err.message }));
  proxyReq.write(JSON.stringify({ coordinates }));
  proxyReq.end();
});

app.listen(3000, () => console.log('Proxy listening on :3000'));
```

Lancez avec :
```bash
npm install express cors
export OPEN_ROUTE_SERVICE_API_KEY=votre-clé
node proxy.js
```

Puis modifiez `lib/services/routing_service.dart` pour appeler votre proxy local :
```dart
final url = Uri.parse('http://localhost:3000/api/route');
```

## 🐛 Troubleshooting

### "No devices connected"
- Lancez sur Chrome : `flutter run -d chrome`
- Ou émulateur Android/iOS : créez un AVD et relancez `flutter run`

### "OPEN_ROUTE_SERVICE_API_KEY not found in .env"
- Vérifiez que le fichier `.env` existe à la racine du projet
- Vérifiez l'indentation (pas de guillemets autour des valeurs)
- Les appels routiers retourneront 0 km si la clé est manquante

### "SUPABASE_URL not found"
- L'app fonctionnera en fallback local
- L'historique sera stocké dans `SharedPreferences` local
- Les appels d'authentification seront loggés mais non synchronisés

### Erreurs de compilation
- Lancez `flutter pub get` pour réinstaller les dépendances
- Lancez `flutter analyze` pour vérifier les erreurs
- Sur Windows, vous pouvez avoir besoin de `flutter create .` pour ajouter le support web/desktop

## 🔗 API Documentation

- **OpenRouteService** : https://openrouteservice.org/docs/
- **Nominatim** : https://nominatim.org/release-docs/latest/api/
- **Supabase** : https://supabase.com/docs
- **Flutter Map** : https://github.com/fleaflet/flutter_map

## 📄 Licence

MIT

---

**Créé le**: 26 février 2026  
**Framework**: Flutter  
**Backend**: Supabase + APIs externes

**Innovation**

- Fonctionnalités à ajouter pour rendre l'application innovante :
  - Routage en temps réel avec données de trafic et incidents (intégration d'APIs de trafic)
  - Itinéraires multimodaux (vélo, marche, transports en commun) et optimisation porte-à-porte
  - Navigation en réalité augmentée (AR) pour le guidage du dernier kilomètre
  - Suggestions de trajets personnalisées via apprentissage automatique (préférences et historique)
  - Cartes vectorielles et capacités offline complètes (tuiles + calcul d'itinéraires hors-ligne)
  - Co-navigation et planification collaborative en temps réel (partage de position/ETA)
  - Gamification (récompenses pour itinéraires économes / écologiques) et défis sociaux
  - Intégration IoT / télémétrie (consommation véhicule, planification charge pour VE)

**Complément**

- Améliorations pour rendre l'application plus robuste et prête pour la production :
  - Suite de tests (unitaires, intégration, E2E) et pipeline CI/CD automatisé
  - Monitoring et reporting d'erreurs (Sentry ou équivalent) + logs structurés
  - Politique de sécurité côté serveur (RLS Supabase), validations serveur et sauvegardes régulières
  - Mécanismes de retry exponentiels, timeouts et circuit-breaker pour appels aux APIs externes
  - Rate limiting côté client/serveur et gestion des quotas d'API (ors, nominatim, etc.)
  - Gestion UX des erreurs et messages localisés, fallback gracefully quand les services externes manquent
  - Migrations de schéma et scripts de seed, plan de backup/restore pour la base de données
  - Accessibilité (a11y), internationalisation (i18n) et optimisation des performances (profiling)

