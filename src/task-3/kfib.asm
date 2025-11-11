section .text
global kfib

kfib:
    enter 0, 0
    push ebx
    push esi
    push edi

    ; eax = n, ecx = K
    mov eax, [ebp + 8]
    mov ecx, [ebp + 12]

    ; caz de bază: n < K
    cmp eax, ecx
    jl .less_than_k

    ; caz de bază: n == K
    je .equal_to_k

    ; altfel: sum = 0
    xor edi, edi          ; edi = sum
    xor esi, esi          ; esi = i = 0

.loop:
    inc esi               ; i++

    mov ebx, eax          ; ebx = n
    sub ebx, esi          ; ebx = n - i

    cmp ebx, 0
    jle .skip_call        ; dacă n - i <= 0, nu apelăm

    push eax ; aici regino
    push ecx              ; push K
    push ebx              ; push (n - i)
    call kfib
    add esp, 8

    add edi, eax
    pop eax; aici regino

.skip_call:
    cmp esi, ecx
    jl .loop

    mov eax, edi
    jmp .done

.less_than_k:
    xor eax, eax
    jmp .done

.equal_to_k:
    mov eax, 1
    jmp .done

.done:
    pop edi
    pop esi
    pop ebx
    leave
    ret