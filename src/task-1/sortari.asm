; definim structura data
; ----------------------------
;   struct node {
;    int val;
;    struct node* next;
;   };
; ----------------------------
section .bss
struc node
    .val   resd 1
    .next  resd 1
endstruc

section .text
global sort

;; struct node* sort(int n, struct node* node);
;   The function will link the nodes in the array
;   in ascending order and will return the address
;   of the new found head of the list
; @params:
;   n -> the number of nodes in the array
;   node -> a pointer to the beginning in the array
;   @returns:
;   the address of the head of the sorted list

sort:
    ;create a new stack frame
    enter 0, 0
    push ebx
    push ecx
    push edx
    push esi
    push edi

    ;punem adresa vectorului de noduri in esi
    mov esi, [ebp + 12]
    ;punem nr de noduri in edx
    mov edx, [ebp + 8]

    ; pune in edi, lista (adresa vectorul)
    mov edi, esi

    ;incepem de la 1 conform algoritmului
    mov ecx, 1
loop_sort:
    ;daca am parcurs toate nodurile ne oprim
    cmp ecx, edx
    jge end_sort

    ;salvam contorul si nr de noduri
    push ecx
    push edx

    ;punem in eax valoarea nodului curent si comparam cu valorea din head
    ;verificam cazul special pentru inserarea la inceputul listei
    mov eax, [esi + ecx*node_size + node.val]
    cmp eax, [edi + node.val]
    jl insert_head

    ;salvam lista si index ul curent
    push edi

find_insertion:
    ;cat timp lista mai are noduri (while edi->next!=NULL)
    cmp dword [edi + node.next], 0
    je end_find

    ;comparam nodul curent eax si urmatorul (sorted->val >= createNode->val)
    mov eax, [edi + node.next]
    mov eax, [eax + node.val]

    ;comparam nodul din bucla cu nodul curent
    cmp eax, [esi + ecx*node_size + node.val]
    jg end_find

    ;continuam sa interam prin lista (current = current->next )
    mov edi, [edi + node.next]
    jmp find_insertion

end_find:
    ;la final inseram nodul pe pozitia corecta

    ;nodul curent pointeaza catre nodul vechi (createNode->next = curr->next)
    mov eax, [edi + node.next]
    mov dword [esi + ecx*node_size + node.next], eax

    ;curr->next = createNode
    lea eax, [esi + ecx*node_size]
    mov dword [edi + node.next], eax

    ;restauram lista deoarecere am iterat prin ea
    pop edi
    jmp increase_index

insert_head:
    ; inseram nodul la inceput: createNode->next = sorted;
    mov dword [esi + ecx*node_size + node.next], edi

    ; sorted = createNode;
    lea edi, [esi + ecx*node_size]

increase_index:

    pop edx
    pop ecx
    inc ecx
    jmp loop_sort

end_sort:
    ;lista rezultata este in edi
    mov eax, edi
    pop edi
    pop esi
    pop edx
    pop ecx
    pop ebx
    leave
    ret
