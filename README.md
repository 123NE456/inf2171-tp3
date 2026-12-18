# TP3 — Comparaison des algorithmes Fibonacci et Pell

**Cours :** INF2171 — Architecture des ordinateurs  
**Session :** Automne 2026  
**Architecture :** RISC-V 64 bits (RV64)  
**Environnement d’exécution :** RARS

---

## 1. Présentation du projet

Ce travail pratique consiste à implémenter et à comparer plusieurs méthodes de calcul des suites de Fibonacci et de Pell en assembleur RISC-V 64 bits.

Pour chacune des deux suites, quatre approches sont étudiées :

1. Calcul itératif ;
2. Calcul récursif naïf ;
3. Mémoïsation à l’aide d’un arbre binaire de recherche (BST) ;
4. Mémoïsation à l’aide d’un tableau alloué dynamiquement.

Le programme calcule les valeurs demandées et mesure le nombre d’instructions exécutées par chaque routine à l’aide du registre `instret`. Les résultats permettent de comparer le coût des différentes stratégies lorsque `n` augmente.

## 2. Objectifs

- Mettre en pratique les conventions d’appel de fonctions en RISC-V RV64.
- Gérer les appels récursifs et la sauvegarde des registres.
- Utiliser l’allocation dynamique de mémoire.
- Implémenter une structure de données arborescente et un tableau de mémoïsation.
- Mesurer les instructions exécutées avec `instret`.
- Comparer expérimentalement les performances des algorithmes.

## 3. Contenu du dépôt

| Fichier | Description |
|---|---|
| `perf.s` | Programme principal et implémentation des routines en assembleur RISC-V. |
| `resultats_fibonacci.txt` | Résultats et compteurs d’instructions pour Fibonacci. |
| `resultats_pell.txt` | Résultats et compteurs d’instructions pour Pell. |
| `TP3_Comparaison_Finale.xlsx` | Tableaux comparatifs, graphiques et analyse des mesures. |
| `README.md` | Présentation du projet et instructions d’exécution. |

Les fichiers de résultats et le classeur Excel sont les artefacts d’analyse produits à partir des exécutions du programme.

## 4. Description des algorithmes

### 4.1 Suite de Fibonacci

La suite est définie par :

\[
F(0)=0,\qquad F(1)=1
\]

\[
F(n)=F(n-1)+F(n-2),\quad n\geq 2
\]

Les quatre implémentations sont :

- **Itérative (`fib_iter`)** : calcule successivement les termes en conservant les deux valeurs précédentes.
- **Récursive (`fib_recur`)** : applique directement la définition mathématique, sans mémorisation des résultats intermédiaires.
- **Mémoïsation BST (`fib_memo_bst`)** : recherche les valeurs déjà calculées dans un arbre binaire de recherche et insère les nouveaux résultats.
- **Mémoïsation tableau (`fib_memo_arr`)** : conserve les résultats intermédiaires dans un tableau dynamique indexé par `n`.

### 4.2 Suite de Pell

La suite est définie par :

\[
P(0)=0,\qquad P(1)=1
\]

\[
P(n)=2P(n-1)+P(n-2),\quad n\geq 2
\]

Les quatre implémentations suivent les mêmes stratégies que Fibonacci :

- **Itérative (`pell_iter`)** ;
- **Récursive (`pell_recur`)** ;
- **Mémoïsation BST (`pell_memo_bst`)** ;
- **Mémoïsation tableau (`pell_memo_arr`)**.

### 4.3 Structures de données

**Arbre binaire de recherche (BST)**

Chaque nœud contient les informations nécessaires pour représenter une clé, la valeur calculée ainsi que les pointeurs vers les sous-arbres gauche et droit. Les nœuds sont alloués dynamiquement. Les arbres sont affichés après le calcul selon le format :

```text
(clé-valeur(enfant gauche)(enfant droit))
```

Un sous-arbre vide est représenté par `()`.

**Tableau de mémoïsation**

Un espace mémoire dynamique est réservé pour stocker les valeurs déjà calculées. Chaque case correspond à un indice de la suite. Le tableau est affiché après l’exécution de la routine de mémoïsation.

## 5. Mesure des performances

Le programme utilise le registre `instret` pour relever le nombre d’instructions retirées pendant l’exécution de chaque routine.

La mesure est effectuée immédiatement avant et après l’appel :

```asm
csrr s3, instret
call fib_iter
csrr s4, instret
sub a1, s4, s3
```

Le nombre d’instructions mesuré correspond à la différence entre les deux lectures du registre.

**Important :** les mesures portent sur l’exécution des routines. Les opérations de préparation, notamment l’allocation et l’initialisation des structures de mémoïsation ainsi que l’affichage des résultats, sont réalisées en dehors de la zone mesurée.

## 6. Exécution

### Prérequis

- Java installé ;
- RARS avec le support de l’architecture RV64 ;
- le fichier `perf.s`.

### Lancement avec RARS

Depuis le répertoire contenant `perf.s`, le programme peut être lancé avec :

```powershell
java -jar "C:\Users\judes\Downloads\rars-flatlaf.jar" rv64 perf.s
```

Sans argument, le programme exécute automatiquement les six valeurs de test :

```text
2, 5, 10, 15, 20, 25
```

Il est également possible de fournir un seul argument entier compris entre `0` et `25` afin de n’exécuter qu’un cas. Dans RARS, ce nombre doit être transmis comme argument du programme.

Exemple de valeur à tester :

```text
15
```

Le programme vérifie le nombre et le format des arguments. Une valeur invalide ou supérieure à 25 déclenche un message d’erreur. La limite de 25 permet notamment de conserver les valeurs calculées dans la plage des entiers signés 32 bits pour les tests réalisés.

## 7. Jeux de tests et résultats

Les six valeurs utilisées pour la comparaison sont :

| `n` | Fibonacci `F(n)` | Pell `P(n)` |
|---:|---:|---:|
| 2 | 1 | 2 |
| 5 | 5 | 29 |
| 10 | 55 | 2 378 |
| 15 | 610 | 195 025 |
| 20 | 6 765 | 15 994 428 |
| 25 | 75 025 | 1 311 738 121 |

Pour chaque valeur, les quatre méthodes doivent produire le même résultat pour une suite donnée. Le programme affiche également les compteurs d’instructions et les structures utilisées par les versions mémoïsées.

Les mesures détaillées sont conservées dans les deux fichiers texte et reprises dans le classeur Excel.

## 8. Analyse et observations

Les mesures mettent en évidence des différences importantes entre les approches :

- **Itératif :** le nombre d’instructions augmente de façon linéaire avec `n`. Cette méthode présente un faible coût et ne nécessite qu’un espace de travail constant.
- **Récursif naïf :** le nombre d’instructions augmente très rapidement, car les mêmes sous-problèmes sont recalculés plusieurs fois. Cette approche devient nettement la plus coûteuse lorsque `n` augmente.
- **Mémoïsation par tableau :** chaque sous-problème est calculé une seule fois et conservé dans une case. Cette méthode réduit fortement le travail par rapport à la récursion naïve.
- **Mémoïsation par BST :** les résultats sont également réutilisés, mais les opérations de recherche et d’insertion ont un coût supplémentaire. Dans cette implémentation, les clés sont insérées dans l’ordre croissant, ce qui produit un arbre fortement déséquilibré, essentiellement orienté vers la droite. Les recherches peuvent alors devenir linéaires et le coût cumulé peut atteindre un comportement quadratique.

Le tableau dynamique est donc plus efficace que le BST dans les mesures obtenues, tandis que la méthode itérative reste la plus légère en nombre d’instructions. La récursion naïve illustre clairement l’effet de la répétition des calculs.

Les graphiques et les tableaux du classeur `TP3_Comparaison_Finale.xlsx` permettent de visualiser ces tendances pour les deux suites.

## 9. Conclusion

Ce travail pratique permet de constater que le choix d’une stratégie algorithmique influence directement le nombre d’instructions exécutées et l’utilisation de la mémoire.

La récursion naïve est simple à exprimer, mais entraîne une répétition importante des calculs. La mémoïsation améliore considérablement cette situation. Le choix de la structure de données reste toutefois déterminant : un tableau indexé directement offre ici un accès plus efficace que le BST déséquilibré. Enfin, l’approche itérative demeure la solution la plus économique pour ces deux suites lorsque seul le calcul du terme demandé est nécessaire.

## 10. Auteur

**JUDES et Thierry**  
INF2171 — Automne 2026
