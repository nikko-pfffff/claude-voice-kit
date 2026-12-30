# Consignes du projet

## Confidentialité (règle absolue)

Ce dépôt est public. Aucune donnée personnelle ni aucun nom d'entreprise ne doit y apparaître, ni dans les fichiers, ni dans les messages de commit, ni dans l'historique Git :

- pas de nom réel, d'e-mail professionnel ou personnel, de chemin du type `/Users/<nom>/` ;
- pas de nom d'employeur, de client ou de domaine d'entreprise ;
- pas de clé, jeton ou nom de fichier de clé SSH.

Le seul identifiant autorisé est le pseudo GitHub du projet, avec son adresse `users.noreply.github.com`. L'identité Git locale du dépôt doit être réglée dessus (`git config user.name` / `user.email`) avant tout commit.

Avant chaque commit ou push, vérifier les fichiers modifiés et l'identité des auteurs (`git log --format='%an <%ae>'`).
