# ============================================================
# TP3 - Fibonacci et nombres de Pell
# INF2171 - Automne 2026
# RISC-V 64 bits
# Auteur : LABE Judes Et Thierry
# Code permanent : LABM64310600 et BECT90050208
# ============================================================


.data
valeurs:    .word 2, 5, 10, 15, 20, 25
nb_valeurs: .word 6

txt_n:          .asciz "\nn = "
txt_fib_i:      .asciz "Fibonacci iteratif : "
txt_pell_i:     .asciz "Pell iteratif : "
txt_fib_r:      .asciz "Fibonacci recursif : "
txt_pell_r:     .asciz "Pell recursif : "
txt_fib_a:      .asciz "Fibonacci tableau : "
txt_pell_a:     .asciz "Pell tableau : "
txt_fib_b:      .asciz "Fibonacci BST : "
txt_pell_b:     .asciz "Pell BST : "
txt_tab_fib:    .asciz "Tableau Fibonacci : ["
txt_tab_pell:   .asciz "Tableau Pell : ["
txt_bst_fib:    .asciz "Arbre Fibonacci : "
txt_bst_pell:   .asciz "Arbre Pell : "
txt_erreur_arg: .asciz "Erreur : fournissez un entier entre 0 et 25.\n"
txt_erreur_mem: .asciz "Erreur : allocation memoire impossible.\n"

.text
.globl main

# ============================================================
# MAIN
# Sans argument : execute les six tests 2, 5, 10, 15, 20, 25.
# Avec un argument : execute uniquement la valeur demandee.
# RARS fournit argc dans a0 et argv dans a1.
# En RV64 avec RARS, les pointeurs argv sont des mots de 32 bits.
# ============================================================

main:
    # Cadre de pile de 112 octets (alignement de 16 octets).
    addi sp, sp, -112
    sd ra, 104(sp)
    sd s0, 96(sp)
    sd s1, 88(sp)
    sd s2, 80(sp)
    sd s3, 72(sp)
    sd s4, 64(sp)
    sd s5, 56(sp)
    sd s6, 48(sp)
    sd s7, 40(sp)
    sd s8, 32(sp)

    # Les deux racines BST sont locales a main :
    # 0(sp) = racine Fibonacci ; 8(sp) = racine Pell.
    sd zero, 0(sp)
    sd zero, 8(sp)

    mv s0, a0                  # argc
    mv s1, a1                  # argv
    li s8, 0                   # mode 0 = serie des six tests

    # Si un argument est fourni, le convertir en entier.
    beqz s0, initialiser_serie
    li t0, 1
    bne s0, t0, erreur_argument

    # RARS : argv contient directement les arguments utilisateur.
    # Les entrees du tableau argv sont des mots de 32 bits.
    lw s1, 0(s1)
    li s2, 0                   # accumulateur decimal

conversion_argument:
    lbu t1, 0(s1)
    beqz t1, conversion_terminee

    li t2, 48                  # ASCII '0'
    blt t1, t2, erreur_argument
    li t2, 57                  # ASCII '9'
    bgt t1, t2, erreur_argument

    addi t1, t1, -48
    li t2, 10
    mul s2, s2, t2
    add s2, s2, t1

    # Le TP teste jusqu'a 25 ; cette borne evite aussi
    # le debordement des valeurs de Pell en entier signe.
    li t2, 25
    bgt s2, t2, erreur_argument

    addi s1, s1, 1
    j conversion_argument

conversion_terminee:
    li s8, 1                   # mode 1 = une seule valeur
    j boucle_tests

initialiser_serie:
    la s6, valeurs             # adresse des six valeurs de test
    lw s7, nb_valeurs          # nombre de valeurs restantes

boucle_tests:
    # Selectionner le n courant.
    beqz s8, prendre_valeur_serie
    li t0, 1
    beq s8, t0, valeur_unique
    j fin_programme

prendre_valeur_serie:
    beqz s7, fin_programme
    lw s2, 0(s6)
    addi s6, s6, 4
    addi s7, s7, -1
    j executer_tests

valeur_unique:
    li s8, 2                   # la valeur unique ne sera executee qu'une fois

executer_tests:
    # Afficher n.
    la a0, txt_n
    li a7, 4
    ecall
    mv a0, s2
    li a7, 1
    ecall
    li a0, 10
    li a7, 11
    ecall

    # --------------------------------------------------------
    # 1. Fibonacci iteratif
    # --------------------------------------------------------
    la a0, txt_fib_i
    li a7, 4
    ecall
    mv a0, s2
    csrr s3, instret
    call fib_iter
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    # --------------------------------------------------------
    # 2. Pell iteratif
    # --------------------------------------------------------
    la a0, txt_pell_i
    li a7, 4
    ecall
    mv a0, s2
    csrr s3, instret
    call pell_iter
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    # --------------------------------------------------------
    # 3. Fibonacci recursif
    # --------------------------------------------------------
    la a0, txt_fib_r
    li a7, 4
    ecall
    mv a0, s2
    csrr s3, instret
    call fib_recur
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    # --------------------------------------------------------
    # 4. Pell recursif
    # --------------------------------------------------------
    la a0, txt_pell_r
    li a7, 4
    ecall
    mv a0, s2
    csrr s3, instret
    call pell_recur
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    # --------------------------------------------------------
    # 5. Fibonacci avec tableau dynamique
    # Allocation et initialisation hors de la mesure.
    # --------------------------------------------------------
    addi a0, s2, 1
    slli a0, a0, 3             # (n + 1) * 8 octets
    li a7, 9
    ecall
    li t0, -1
    beq a0, t0, erreur_memoire
    mv s5, a0

    mv t0, s5
    addi t1, s2, 1
fib_initialiser_tableau:
    beqz t1, fib_tableau_initialise
    sd zero, 0(t0)
    addi t0, t0, 8
    addi t1, t1, -1
    j fib_initialiser_tableau

fib_tableau_initialise:
    # Le cas de base F(1)=1 est place dans le cache.
    beqz s2, fib_tableau_lancer
    li t0, 1
    sd t0, 8(s5)

fib_tableau_lancer:
    la a0, txt_fib_a
    li a7, 4
    ecall
    mv a0, s5
    mv a1, s2
    csrr s3, instret
    call fib_memo_arr
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    # Afficher le tableau apres le retour de la routine mesuree.
    la a0, txt_tab_fib
    li a7, 4
    ecall
    mv a0, s5
    mv a1, s2
    call afficher_tableau

    # --------------------------------------------------------
    # 6. Pell avec tableau dynamique
    # --------------------------------------------------------
    addi a0, s2, 1
    slli a0, a0, 3
    li a7, 9
    ecall
    li t0, -1
    beq a0, t0, erreur_memoire
    mv s5, a0

    mv t0, s5
    addi t1, s2, 1
pell_initialiser_tableau:
    beqz t1, pell_tableau_initialise
    sd zero, 0(t0)
    addi t0, t0, 8
    addi t1, t1, -1
    j pell_initialiser_tableau

pell_tableau_initialise:
    # Le cas de base P(1)=1 est place dans le cache.
    beqz s2, pell_tableau_lancer
    li t0, 1
    sd t0, 8(s5)

pell_tableau_lancer:
    la a0, txt_pell_a
    li a7, 4
    ecall
    mv a0, s5
    mv a1, s2
    csrr s3, instret
    call pell_memo_arr
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    la a0, txt_tab_pell
    li a7, 4
    ecall
    mv a0, s5
    mv a1, s2
    call afficher_tableau

    # --------------------------------------------------------
    # 7. Fibonacci avec BST local
    # --------------------------------------------------------
    sd zero, 0(sp)             # arbre neuf pour ce test
    la a0, txt_fib_b
    li a7, 4
    ecall
    mv a0, sp                 # adresse de la racine locale
    mv a1, s2
    csrr s3, instret
    call fib_memo_bst
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    la a0, txt_bst_fib
    li a7, 4
    ecall
    ld a0, 0(sp)
    call afficher_bst
    li a0, 10
    li a7, 11
    ecall

    # --------------------------------------------------------
    # 8. Pell avec BST local
    # --------------------------------------------------------
    sd zero, 8(sp)             # arbre neuf pour ce test
    la a0, txt_pell_b
    li a7, 4
    ecall
    addi a0, sp, 8             # adresse de la racine locale Pell
    mv a1, s2
    csrr s3, instret
    call pell_memo_bst
    csrr s4, instret
    sub a1, s4, s3
    call afficher_mesure

    la a0, txt_bst_pell
    li a7, 4
    ecall
    ld a0, 8(sp)
    call afficher_bst
    li a0, 10
    li a7, 11
    ecall

    j boucle_tests

erreur_argument:
    la a0, txt_erreur_arg
    li a7, 4
    ecall
    j fin_programme

erreur_memoire:
    la a0, txt_erreur_mem
    li a7, 4
    ecall

fin_programme:
    ld s8, 32(sp)
    ld s7, 40(sp)
    ld s6, 48(sp)
    ld s5, 56(sp)
    ld s4, 64(sp)
    ld s3, 72(sp)
    ld s2, 80(sp)
    ld s1, 88(sp)
    ld s0, 96(sp)
    ld ra, 104(sp)
    addi sp, sp, 112
    li a7, 10
    ecall


# ============================================================
# AFFICHER_MESURE
# Entrees : a0 = resultat
#           a1 = nombre d'instructions
# ============================================================

afficher_mesure:
    addi sp, sp, -16
    sd s0, 8(sp)
    sd s1, 0(sp)

    mv s0, a0
    mv s1, a1

    # Afficher le resultat
    mv a0, s0
    li a7, 1
    ecall

    # Afficher " | "
    li a0, 32
    li a7, 11
    ecall

    li a0, 124
    li a7, 11
    ecall

    li a0, 32
    li a7, 11
    ecall

    # Afficher le nombre d'instructions
    mv a0, s1
    li a7, 1
    ecall

    # Retour a la ligne
    li a0, 10
    li a7, 11
    ecall

    ld s1, 0(sp)
    ld s0, 8(sp)
    addi sp, sp, 16
    ret


# ============================================================
# AFFICHER_TABLEAU
# Entrees : a0 = adresse du tableau ; a1 = n
# Affiche les cases de 0 a n, hors de la mesure instret.
# ============================================================

afficher_tableau:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)
    sd s2, 0(sp)

    mv s0, a0
    mv s2, a1
    li s1, 0

afficher_tableau_boucle:
    bge s1, s2, afficher_tableau_fin

    beqz s1, afficher_tableau_valeur
    li a0, 44                  # ','
    li a7, 11
    ecall
    li a0, 32                  # espace
    li a7, 11
    ecall

afficher_tableau_valeur:
    slli t0, s1, 3
    add t0, s0, t0
    ld a0, 0(t0)
    li a7, 1
    ecall

    addi s1, s1, 1
    j afficher_tableau_boucle

afficher_tableau_fin:
    li a0, 93                  # ']'
    li a7, 11
    ecall
    li a0, 10                  # retour a la ligne
    li a7, 11
    ecall

    ld s2, 0(sp)
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret


# ============================================================
# AFFICHER_BST
# Entree : a0 = adresse d'un noeud (0 si arbre vide)
# Format : (cle-valeur(enfant gauche)(enfant droit))
# Un enfant absent est affiche comme ().
# ============================================================

afficher_bst:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)

    mv s0, a0
    bnez s0, afficher_bst_noeud

    li a0, 40                  # '('
    li a7, 11
    ecall
    li a0, 41                  # ')'
    li a7, 11
    ecall
    j afficher_bst_fin

afficher_bst_noeud:
    li a0, 40                  # '('
    li a7, 11
    ecall

    lw a0, 16(s0)              # cle
    li a7, 1
    ecall

    li a0, 45                  # '-'
    li a7, 11
    ecall

    lw a0, 20(s0)              # valeur
    li a7, 1
    ecall

    ld a0, 0(s0)               # enfant gauche
    call afficher_bst

    ld a0, 8(s0)               # enfant droit
    call afficher_bst

    li a0, 41                  # ')'
    li a7, 11
    ecall

afficher_bst_fin:
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret


# ============================================================
# FIBONACCI ITERATIF
# Entree : a0 = n
# Sortie : a0 = F(n)
# ============================================================

fib_iter:
    li t0, 2
    blt a0, t0, fib_iter_base

    li t1, 0
    li t2, 1
    li t3, 2

fib_iter_boucle:
    bgt t3, a0, fib_iter_fin

    add t4, t1, t2
    mv t1, t2
    mv t2, t4

    addi t3, t3, 1
    j fib_iter_boucle

fib_iter_fin:
    mv a0, t2
    ret

fib_iter_base:
    ret


# ============================================================
# PELL ITERATIF
# Entree : a0 = n
# Sortie : a0 = P(n)
# ============================================================

pell_iter:
    li t0, 2
    blt a0, t0, pell_iter_base

    li t1, 0
    li t2, 1
    li t3, 2

pell_iter_boucle:
    bgt t3, a0, pell_iter_fin

    slli t4, t2, 1
    add t4, t4, t1

    mv t1, t2
    mv t2, t4

    addi t3, t3, 1
    j pell_iter_boucle

pell_iter_fin:
    mv a0, t2
    ret

pell_iter_base:
    ret


# ============================================================
# FIBONACCI RECURSIF
# Entree : a0 = n
# Sortie : a0 = F(n)
# ============================================================

fib_recur:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)

    mv s0, a0

    li t0, 2
    blt s0, t0, fib_recur_base

    addi a0, s0, -1
    call fib_recur
    mv s1, a0

    addi a0, s0, -2
    call fib_recur

    add a0, a0, s1
    j fib_recur_fin

fib_recur_base:
    mv a0, s0

fib_recur_fin:
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret


# ============================================================
# PELL RECURSIF
# Entree : a0 = n
# Sortie : a0 = P(n)
# ============================================================

pell_recur:
    addi sp, sp, -32
    sd ra, 24(sp)
    sd s0, 16(sp)
    sd s1, 8(sp)

    mv s0, a0

    li t0, 2
    blt s0, t0, pell_recur_base

    addi a0, s0, -2
    call pell_recur
    mv s1, a0

    addi a0, s0, -1
    call pell_recur

    slli a0, a0, 1
    add a0, a0, s1
    j pell_recur_fin

pell_recur_base:
    mv a0, s0

pell_recur_fin:
    ld s1, 8(sp)
    ld s0, 16(sp)
    ld ra, 24(sp)
    addi sp, sp, 32
    ret


# ============================================================
# FIBONACCI AVEC TABLEAU DE MEMOISATION
# Entrees : a0 = adresse du tableau
#           a1 = n
# Sortie  : a0 = F(n)
# Chaque case occupe 8 octets.
# ============================================================

fib_memo_arr:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)

    mv s0, a0
    mv s1, a1

    li t0, 2
    blt s1, t0, fib_arr_base

    # Chercher F(n-1)
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld s2, 0(t0)

    bnez s2, fib_arr_droite

    mv a0, s0
    addi a1, s1, -1
    call fib_memo_arr
    mv s2, a0

    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    sd s2, 0(t0)

fib_arr_droite:
    # Chercher F(n-2)
    addi t0, s1, -2
    slli t0, t0, 3
    add t0, s0, t0
    ld s3, 0(t0)

    bnez s3, fib_arr_resultat

    mv a0, s0
    addi a1, s1, -2
    call fib_memo_arr
    mv s3, a0

    addi t0, s1, -2
    slli t0, t0, 3
    add t0, s0, t0
    sd s3, 0(t0)

fib_arr_resultat:
    add a0, s2, s3
    j fib_arr_fin

fib_arr_base:
    mv a0, s1

fib_arr_fin:
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret


# ============================================================
# PELL AVEC TABLEAU DE MEMOISATION
# Entrees : a0 = adresse du tableau
#           a1 = n
# Sortie  : a0 = P(n)
# ============================================================

pell_memo_arr:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)

    mv s0, a0
    mv s1, a1

    li t0, 2
    blt s1, t0, pell_arr_base

    # Chercher P(n-1)
    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    ld s2, 0(t0)

    bnez s2, pell_arr_droite

    mv a0, s0
    addi a1, s1, -1
    call pell_memo_arr
    mv s2, a0

    addi t0, s1, -1
    slli t0, t0, 3
    add t0, s0, t0
    sd s2, 0(t0)

pell_arr_droite:
    # Chercher P(n-2)
    addi t0, s1, -2
    slli t0, t0, 3
    add t0, s0, t0
    ld s3, 0(t0)

    bnez s3, pell_arr_resultat

    mv a0, s0
    addi a1, s1, -2
    call pell_memo_arr
    mv s3, a0

    addi t0, s1, -2
    slli t0, t0, 3
    add t0, s0, t0
    sd s3, 0(t0)

pell_arr_resultat:
    slli t0, s2, 1
    add a0, t0, s3
    j pell_arr_fin

pell_arr_base:
    mv a0, s1

pell_arr_fin:
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret


# ============================================================
# RECHERCHE DANS LE BST
# Entrees : a0 = adresse de la racine
#           a1 = cle recherchee
# Sortie  : a0 = adresse du noeud ou 0
#
# Structure du noeud :
#   offset 0  : fils gauche (8 octets)
#   offset 8  : fils droit  (8 octets)
#   offset 16 : cle         (4 octets)
#   offset 20 : valeur      (4 octets)
# ============================================================

bst_recherche:
    mv t0, a0
    mv t1, a1

bst_recherche_boucle:
    beqz t0, bst_recherche_absent

    lw t2, 16(t0)
    beq t1, t2, bst_recherche_trouve
    blt t1, t2, bst_recherche_gauche

    ld t0, 8(t0)
    j bst_recherche_boucle

bst_recherche_gauche:
    ld t0, 0(t0)
    j bst_recherche_boucle

bst_recherche_trouve:
    mv a0, t0
    ret

bst_recherche_absent:
    li a0, 0
    ret


# ============================================================
# INSERTION DANS LE BST
# Entrees : a0 = adresse du pointeur racine
#           a1 = cle
#           a2 = valeur
# Sortie  : a0 = adresse du noeud cree
# Allocation dynamique de 24 octets.
# ============================================================

bst_inserer:
    addi sp, sp, -32
    sd s0, 24(sp)
    sd s1, 16(sp)
    sd s2, 8(sp)

    mv s0, a0
    mv s1, a1
    mv s2, a2

bst_inserer_boucle:
    ld t0, 0(s0)
    beqz t0, bst_inserer_creer

    lw t1, 16(t0)
    blt s1, t1, bst_inserer_gauche

    addi s0, t0, 8
    j bst_inserer_boucle

bst_inserer_gauche:
    mv s0, t0
    j bst_inserer_boucle

bst_inserer_creer:
    li a0, 24
    li a7, 9
    ecall

    # Initialisation du noeud
    sd zero, 0(a0)
    sd zero, 8(a0)
    sw s1, 16(a0)
    sw s2, 20(a0)

    # Rattacher le noeud a l'arbre
    sd a0, 0(s0)

    ld s2, 8(sp)
    ld s1, 16(sp)
    ld s0, 24(sp)
    addi sp, sp, 32
    ret


# ============================================================
# FIBONACCI AVEC MEMOISATION BST
# Entrees : a0 = adresse du pointeur racine
#           a1 = n
# Sortie  : a0 = F(n)
# ============================================================

fib_memo_bst:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)

    mv s0, a0
    mv s1, a1

    li t0, 2
    blt s1, t0, fib_bst_base

    # Recherche de la cle n-1
    ld a0, 0(s0)
    addi a1, s1, -1
    call bst_recherche
    beqz a0, fib_bst_calc_gauche

    lw s2, 20(a0)
    j fib_bst_droite

fib_bst_calc_gauche:
    mv a0, s0
    addi a1, s1, -1
    call fib_memo_bst
    mv s2, a0

    mv a0, s0
    addi a1, s1, -1
    mv a2, s2
    call bst_inserer

fib_bst_droite:
    # Recherche de la cle n-2
    ld a0, 0(s0)
    addi a1, s1, -2
    call bst_recherche
    beqz a0, fib_bst_calc_droite

    lw s3, 20(a0)
    j fib_bst_resultat

fib_bst_calc_droite:
    mv a0, s0
    addi a1, s1, -2
    call fib_memo_bst
    mv s3, a0

    mv a0, s0
    addi a1, s1, -2
    mv a2, s3
    call bst_inserer

fib_bst_resultat:
    add a0, s2, s3
    j fib_bst_fin

fib_bst_base:
    mv a0, s1

fib_bst_fin:
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret


# ============================================================
# PELL AVEC MEMOISATION BST
# Entrees : a0 = adresse du pointeur racine
#           a1 = n
# Sortie  : a0 = P(n)
# ============================================================

pell_memo_bst:
    addi sp, sp, -48
    sd ra, 40(sp)
    sd s0, 32(sp)
    sd s1, 24(sp)
    sd s2, 16(sp)
    sd s3, 8(sp)

    mv s0, a0
    mv s1, a1

    li t0, 2
    blt s1, t0, pell_bst_base

    # Recherche de la cle n-1
    ld a0, 0(s0)
    addi a1, s1, -1
    call bst_recherche
    beqz a0, pell_bst_calc_gauche

    lw s2, 20(a0)
    j pell_bst_droite

pell_bst_calc_gauche:
    mv a0, s0
    addi a1, s1, -1
    call pell_memo_bst
    mv s2, a0

    mv a0, s0
    addi a1, s1, -1
    mv a2, s2
    call bst_inserer

pell_bst_droite:
    # Recherche de la cle n-2
    ld a0, 0(s0)
    addi a1, s1, -2
    call bst_recherche
    beqz a0, pell_bst_calc_droite

    lw s3, 20(a0)
    j pell_bst_resultat

pell_bst_calc_droite:
    mv a0, s0
    addi a1, s1, -2
    call pell_memo_bst
    mv s3, a0

    mv a0, s0
    addi a1, s1, -2
    mv a2, s3
    call bst_inserer

pell_bst_resultat:
    slli t0, s2, 1
    add a0, t0, s3
    j pell_bst_fin

pell_bst_base:
    mv a0, s1

pell_bst_fin:
    ld s3, 8(sp)
    ld s2, 16(sp)
    ld s1, 24(sp)
    ld s0, 32(sp)
    ld ra, 40(sp)
    addi sp, sp, 48
    ret
