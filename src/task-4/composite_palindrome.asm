section .text
global check_palindrome
global composite_palindrome
extern malloc, strlen, strcat, strdup, strcmp, free

check_palindrome:
    ;create new stack frame
    enter 0, 0
    ;din cauza unor apeluri "cdlec" trebuie sa pastram valorile registrelor
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ;punem in esi adresa sirului , primul argument
    mov esi, [ebp + 8]
    ;punem in edx lungimea, al doilea arugment
    mov edx, [ebp + 12]

    ;corntorul din stanga ecx, porneste de la zero
    xor ecx, ecx
    ;contorul din dreapta, edx, porneste de la length - 1, sarim peste null
    dec edx

loop_verify:
    ;ne oprim cand stanga >= dreapta
    cmp ecx, edx
    jge correct

    ;punem caracterele din stanga si drepata sirului in bl si bh
    mov bl, byte [esi + ecx]
    mov bh, byte [esi + edx]

    ;sirul nu este palindrom daca sunt diferite
    cmp bl, bh
    jne wrong

    ;continuam iterarea
    inc ecx
    dec edx
    jmp loop_verify

correct:
    ;pune 1 in eax, (true) in cazul in care sirul este palindrom
    mov eax, 1
    jmp end_check

wrong:
    ;pune 0, (false) in cazul in care sirul NU este palindrom
    xor eax, eax
    jmp end_check

end_check:
    ;la final restauram stiva
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret


composite_palindrome:
    ;create new stack frame
    enter 0, 0
    ;analog functiei anterioare pastram valorile registrelor pe stiva
    push ebx
    push edx
    push esi
    push edi

    ; punem in ebx adresa vectorului de siruri , words
    mov ebx, [ebp + 8]
    ; punem numarul sirurilor din vector in edx
    mov edx, [ebp + 12]

    ; alocam pe heap, sirul cu lungimea maxima care se poate forma
    xor ecx, ecx
    ; in edi retinem, numarul si pleaca de la 1 pentru caracterul null
    mov edi, 1

calc_len:
    ;ne oprim cand parcugem toate sirurile din vector
    cmp ecx, edx
    jge alloc_mem

    ; punem in esi adresa sirului curent, inmultim ecx cu 4 pentru ca 4 este
    ; lungimea unei adrese <=> sizeof(pointer) = 4 pe 32 biti
    mov esi, [ebx + ecx*4]

    ; strlen modifica anumite registre, asa ca trebuie sa punem pe stiva
    ; registrele de care avem nevoie
    push ecx
    push edx
    push edi

    ;calculam lungimea unui sir prin strlen
    push esi
    call strlen
    ;restauram stiva
    add esp, 4

    pop edi
    pop edx
    pop ecx

    ;adaugam lungimea in edi
    add edi, eax
    inc ecx
    jmp calc_len

alloc_mem:
    ; aici edi contine lungimea totala maxima pentru formarea sirurilor
    ; vom aloca 2 siruri pentru aceasta, unui provizoriu si unul final
    mov esi, edi

    ; edi primul sir provizoriu
    push edi
    call malloc
    ;restauram stiva
    add esp, 4
    mov edi, eax

    ;esi = sirul final
    push esi
    call malloc
    ;pastram stiva intacta
    add esp, 4
    mov esi, eax

    ;initializam sirul final cu NULL
    mov byte [esi], 0

    ; initializam masca edx cu numarul maxim de siruri (15 biti de unu)
    mov edx, 111111111111111b

loop_bitmask:
    ;ne oprim cand masca ajunge 0
    cmp edx, 0
    jle end_bitmask

    ;punem edx pe stiva, pentru a nu se modifica in apel
    push edx
    ;initializam sirul temporar cu NULL
    mov byte [edi], 0

    xor ecx, ecx
    ;salvam din nou numarul de cuvinte in eax de data aceasta
    mov eax, [ebp + 12]
    ; deoarece lucram cu el, il vom pune pe stiva si il vom restaura la fiecare
    ; iteratie
    push eax
loop_words:
    ;ne oprim cand parcurgem tot vectorul de siruri
    pop eax
    cmp ecx, eax
    jge end_loop_words
    push eax

    ;salvam registrele pentru ca urmeaza sa facem modificari
    push ecx
    push edx

    ;punem in eax masca curenta
    mov eax, edx
    shr eax, cl

    ;calculam ultimul bit, facand and cu 1
    ;sarim peste sirul curent in cazul in care bitul nu este 1
    and eax, 1
    ;daca nu este palindrom, continaum iterarea
    cmp eax, 1
    jne increase

    ;daca este 1 inseamna ca trebuie sa concatenam sirul curent la sirul nostru
    mov eax, [ebx + 4* ecx]

    ;apelam strcat pentru concatenare
    push eax
    push edi
    call strcat
    ;pastram stiva intacta, dupa apelul functiei
    add esp, 8

increase:
    ;restauram registrele si continuam iterarea prin vectorul de siruri
    pop edx
    pop ecx
    inc ecx
    jmp loop_words

end_loop_words:
    ;in edi vom avea toate posibilitatile de concatenare ale sirurilor
    ;vedem care dintre acestea este palindrom

    ;calculam lungimea, pentru a o transmite la apelul de functie
    push edi
    call strlen
    ;restauram stiva, 4 pentru un argument pus pe stiva
    add esp, 4
    mov ecx, eax

    ;apelam functia de la subtask 1
    push ecx
    push edi
    call check_palindrome
    ;restauram stiva, 4*2 pentru ca am avut 2 argumente
    add esp, 8

    ;daca sirul NU este palindrom sarim peste el
    cmp eax, 1
    jne no_update

    ; daca este palindrom, verificam daca este mai mare decat sirul final
    ; nu uitam sa punem din nou parametrii de care avem nevoie pentru ca strlen
    ; modifica registrele
    push ecx
    push esi
    call strlen
    ;restauram stiva din cauza apelului de functie
    add esp, 4
    pop ecx

    ;daca sirul esi este mai lung decat edi nu il actualizam
    cmp ecx, eax
    jl no_update

    ;daca lungimea este strict mai mare o actualizam
    cmp ecx, eax
    jne update

    ;daca lungimile sunt egale, comparam lexicografic sirurile
    push esi
    push edi
    call strcmp
    ;restauram stiva
    add esp, 8

    ; comparam rezultatul functiei strcmp cu 0, daca e mai mare nu actualizam
    ; sirul, pentru ca vrem sa-l pastram pe cel mai mic lexicografic
    cmp eax, 0
    jg no_update

update:
    push edi
    call strdup
    ;restauram stiva dupa apel
    add esp, 4
    mov esi, eax
    ;la final esi, va contine doar sirul edi

no_update:
    ;in cazul in care nu actualizam sirul continuam iterarea prin masca
    pop edx
    dec edx
    jmp loop_bitmask

end_bitmask:
    ;mutem adresa sirului obtinut in eax
    mov eax, esi

    ; eliberam sirul daca nu este null
    cmp edi, 0
    jne no_free_edi

    push edi
    call free
    ;resatauram stiva
    add esp, 4

no_free_edi:

    ; eliberam sirul daca nu este null
    cmp esi, 0
    jne no_free_esi

    push esi
    call free
    ;resatauram stiva
    add esp, 4

no_free_esi:
    ;restauram registrele anterioare
    pop esi
    pop edx
    pop ebx
    leave
    ret