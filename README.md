# Mini-projet : Intégration des Systèmes d'Information (ISG Tunis)

**Enseignant :** Dr. Lassaad BAATI  
**Objectif :** Plateforme conteneurisée intégrant Docker (\is_network\), Git privé (\develop\ / \main\), MongoDB (\estaurants\), deux instances Nginx et un pipeline CI/CD Jenkins.

## Architecture et Services
- **Réseau Docker :** \is_network\
- **MongoDB :** Port \27017\ (localhost), collection \estaurants\
- **Nginx 1 & Nginx 2 :** Ports hôtes \8081\ et \8082\ (ports internes \80\ / \443\)
- **Jenkins :** Interface web sur \8080\, communication agent sur \50000\, 2 volumes persistants

## Workflow Git
- Développement actif sur la branche \develop\.
- Publication finale validée sur la branche \main\.