section .text
global sort
global get_words
extern qsort, strcmp, strlen


;; compare(const void *a, const void *b)
; functia compara 2 cuvinte dupa lungime si in caz de egalitate
; comparara lexicografic si returneaza un intreg diferit de zero daca primul
; este mai mic lexicografic decat celalalt, un intreg mai mare ca zero daca
; primul sir e mai mare decat al doilea si 0 in caz ca sirurile sunt egale
compare:
    ;cream un nou cadru al stivei, prologul functiei
    enter 0, 0
    ;vom salva registrele pe stiva inainte de a lucra cu ele
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ;punem in eax const void *a
    mov eax, dword [ebp + 8]
    ;punem in eax const void *b
    mov ebx, dword [ebp + 12]

    ;in esi punem *(char **)a, cast ul se face implicit
    mov esi, dword [eax]
    ;in edi punem *(char **)b
    mov edi, dword [ebx]

    ;calculam lungimea lui esi in ecx
    xor ecx, ecx
    calc_len_a:
    mov al, [esi + ecx]
    ;ne oprim cand ajungem la sfaritul sirului
    cmp al, 0
    je end_len_a

    inc ecx
    jmp calc_len_a
end_len_a:

    ;calculam lungimea lui edi in edx
    xor edx, edx
calc_len_b:
    mov al, byte [edi + edx]
    ;ne oprim cand ajungem la sfaritul sirului
    cmp al, 0
    je end_len_b

    inc edx
    jmp calc_len_b
end_len_b:


    ;comparam lungimile cuvintelor, si in caz de egalitate comparam alfabetic
    cmp ecx, edx
    je compare_lexico

    ;daca lungimile nu sunt egale returnam diferenta lor
    sub ecx, edx
    mov eax, ecx
    jmp end_compare

compare_lexico:
    ;pentru compararea lexicografica folosim strcmp si returnam rezultatul
    push edi
    push esi
    call strcmp
    ;restuaram stiva
    add esp, 8
    ;in eax s-a pus deja rezultatul functiei strcmp deci oprim functia
    jmp end_compare

end_compare:
    ;restuaram inapoi stiva
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret

;; sort(char **words, int number_of_words, int size)
;  functia va trebui sa apeleze qsort pentru soratrea cuvintelor
;  dupa lungime si apoi lexicografix
sort:
    ; create a new stack frame
    enter 0, 0
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ;punem in edi vectorul de cuvinte **words
    mov edi, [ebp + 8]
    ;punem in edi numarul de cuvinte
    mov edx, [ebp + 12]
    ;punem in ecx marimea unui cuvant
    mov ecx, [ebp + 16]

    push dword compare
    push ecx
    push edx
    push edi
    call qsort
    ;restuaram stiva avand in vedere cele 4 push uri date
    add esp, 16

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret

;; get_words(char *s, char **words, int number_of_words)
;  separa stringul s in cuvinte si salveaza cuvintele in words
;  number_of_words reprezinta numarul de cuvinte
get_words:
    ; create a new stack frame
    enter 0, 0
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ;luam de pe stiva numarul de siruri din vectorul words
    mov edx, [ebp+16]
    ;luam de pe stiva adresa vectorul destinatie words
    mov edi, [ebp+12]
    ;luam de pe stiva adresa sirului s
    mov esi, [ebp+8]

    ;ecx reprezinta un contor
    xor ecx, ecx

    ;salvam primul cuvant in esi
    ;initial esi reprezinta toata fraza, ulterior vom inlocui separatorii cu
    ;null pentru a forma cuvintele
    mov [edi], esi
    inc ecx

loop_words:
    cmp ecx, edx
    jge end_loop

    ;verificam primul caracter din esi
    mov al, [esi]

    ;ne oprim daca am ajuns la null
    cmp al, 0
    je end_loop

    ;verificam daca este separator, in caz contrar continuam iterarea prin esi
    cmp al, ' '
    jne increase
    cmp al, ','
    je increase
    cmp al, '.'
    je increase

;daca cuvantul este separator il vom adauga in vectorul de cuvinte
new_word:
    ;punem null in locul separatorului
    mov byte [esi], 0
    ;sarim apoi peste null, astfel incat sa ramana noul cuvant in edi
    inc esi
    ;se pune cuvantul urmator in edi
    mov [edi + 4*ecx], esi

    ;marim indexul cuvantului pentru ca in edi este un cuvant nou
    inc ecx
    jmp loop_words

increase:
    inc esi
    jmp loop_words

end_loop:

    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret
