TEMA 3 - PCLP2/IOCLA
Baran Denis-Constantin
312CC

=================================== Task 1 ====================================

Pentru task-ul acesta am hotarat sa folosesc sortarea prin insertie, deoarece
mi s-a parut mai usor de implementat pentru modificarea legaturilor din lista.
Algoritmul a fost implementat dupa algoritmul din C de pe geeks for geeks:
https://www.geeksforgeeks.org/insertion-sort-for-singly-linked-list/

Am salvat numarul de noduri si adresa si am parcurs nodurile. Am comparat
nodul listei sortate (presupunem ca sortam lista in edi) cu nodul positiei
curente din vector. Asa cum este implementat si algoritmul, inseram nodul la
inceputul listei daca este nevoie. In caz contrar, vom cauta pozitia corecta
pentru a insera nodul. Vom parcurge lista while edi->next!=NULL pana cand se
termina si pana cand valoarea curenta devine mai mica decat valoarea listei,
caz in care vom insera nodul curent pe pozitia respectiva. Nu uitam sa
restauram lista, deoarece a fost parcursa. La final lista rezultata se afla in
edi (edi contine head-ul listei)

=================================== Task 2 ====================================
Pentru a apela functia qsort avem nevoie de o functie de comparare pentru a
putea ordona cuvintele printr-o anumita resctrictie

Am creat functia "compare" pentru a putea compara cuvintele dupa lungime si
apoi lexicografic. Functia in C arata asemanator:
compare(const void *a, const void *b){
    char *c = *(char **)a;
    char *d = *(char **)b;
    if(strlen(c)!=strlen(d))
        return strlen(c)-strlen(d)
    else return strcmp(c,d);
}

Initial punem variabile a si b in registrele eax si ebx, folosi dword deoarece
sunt pointer si pe 32 de biti sizeof(pointer) este 4. Vom dereferentia
pointerii punand continutul in esi si edi. Vom calcula lungimile in ecx si edx.
Salvam lungimile asadar dupa calculul lor in ecx si edx. Returna diferenta daca
lungimile NU sunt egale. In caz de egalitate apelam functia strcmp si returnam
rezultatul functiei

Pentru apelul sort avand deja 3/4 din variabile nu ramane decat sa apelam qsort
folosim functia noastra de comparare. Salvam in edi adresa vectorului de
cuvinte, in edx numarul de cuvinte, in ecx marimea unui cuvant (sizeof(word))
si folosind functia de comparare facuta anterior, apelam functia qsort.

Pentru functia de parsare get_words vom pune null in sirul s astfel incat sa
salvam fiecare cuvant cand este necesar.
Initial in edi (primul cuvant) punem tot sirul din esi (lucram cum pointeri, nu
punem o copie efectiva, astfel incat daca modificam sirul esi vom modifica 
si sirul edi). Facem o bucla pentru a parcurge intregul sir, si iteram astfel
caracter cu caracter pana la intalnirea terminatorului de sir(null). In cazul
in care intalnim un caracter alb (" ,.") vom pune null in locul acestuia in esi
(Pentru cazul initial, sirul intreg din edi se transforma intr-un singur cuvant
si ramane astfel primul sir din edi). Vom sari peste caracterul null adaugat si
folosind aceeasi tehnica, punem restul sirului in edi, ajungand fiecare cuvant
sa fie parsat si pus in vectorul de cuvinte 

=================================== Task 3 ====================================

Vom implementa functia folosindu-ne de functia in C. Cum arata functia in C ?

int kfib(int n, int k) {
    if(n < k)
        return 0;
    if(n==k)
        return 1;
    int s=0;
    for(int i=1;i<=k;i++)
        s = s + kfib(n-i,k);
    return s;
}

Avand acest model vom creea si noi functia recursiva

Mai intai punem toate valorile pe stiva, se poate pentru ca se poate intampla
sa modificam anumite valori de care avem nevoie (rezulta seg fault in checker)
La finalul functiei, evident le scoatem de pe stiva

Vom salva in ebx si edx argumentele functiei. Apoi, gestionam cazurile simple,
cand se returneaza 0 (n < k) si cand se returneaza 1 (n=k). In caz contrar,
trebuie sa calculam suma aferenta formulei. Folosim ecx drept contor (i) si esi
drept suma (s). Label-ul loop_k este for-ul pentru a calcula suma.
In eax punem argumentul "n-i" si apelam recursiv functia kfib. In urma apelului
rezultatul este salvat in eax si il adaugam in suma noastra, esi. :a finalul
forului (loop_k) punem rezultatul sumei in eax si astfel returnam variabila
(scopul label-ului ret_sum)


=================================== Task 4 ====================================

Subtask 1: check_palindrome
Pentru acest task trebuie si aici (dupa cum am vazut la celelalte task uri) sa
pastram valorile registrelor, asa ca le punem pe stiva.

Vom parcurgem stirul si in stanga si in dreapta, verificam 2 cate 2 caractere
daca sunt egale. In cazul in care nu sunt egale marcam eax ca zero, sau 1 in
cazul in care terminam de verificat toata partea stanga cu cea dreapta, caz
care inseamna ca numarul e palindrom.

Subtask 2:
Analog, subtaskului anterior pastram pe stiva registrele. Mutam in ebx vectorul
de siruri si in edx, numarul de siruri. Vom calcula lungimea maxim pe care o
poate avea un sir, insumand lungimile tuturor sirurilor din vector. Facem
aceasta suma pentru a putea aloca dimensiunea necesara pentru sirul nostru
alocat pe heap (Mai dificil sa il realocam cu realloc in assembly). Alocam
memorie pentru 2 siruri, edi si esi, unde edi e un sir temporar, unde vom pune
in el toate posibilitatile de concatenare a sirurilor, iar in esi este sirul
final, unde vom pune doar sirurile palindroame,cele mai lungi, cele mai mici
dpdv lexicografic. 

Intrucat in enunt ni se specifica ca nu trebuie sa interschimbam sirurile si ca
trebuie doar sa le concatenam, nu este necesar sa face o cautare prin toate
concatenarile posibile (backtracking care are 15! posibilitati), ci trebuie sa
facem o cautare ordonata a sirurilor, pastrand ordinea din vectorul de cuvinte
(vom avea 2^15 posibilitati). Pentru aceste posibilitati folosim algoritmul de
bitmasking, pentru care in exercitiul curent, fiecare pozitie reprezinta
aparitia unui subsir din vector (daca este 1 il vom concatena, si 0 in caz
contrar). Astfel vom parcurge o masca de 15 biti (dimensiunea maxima a
sirurilor, dimensiune limitata in enunt). Initial masca este plina de unu,
adica concatenam toate sirurile din vector si decrementam astfel obtinand toate
posibilitatile de concatenare prin acel vector de cuvinte. Ne oprim cand masca
ajunge la 0 (niciun cuvant de concatenat).

Asadar, pornim un for de la edx (15 biti de 1) la 0, si punem null in edi
pentru a goli sirul (strcat va cauta acest null). Vom parcurge toate cuvintele
si extragem bit cu bit din masca (edx shiftat la dreapta de ecx ori), facand
and(si logic) cu 1 pentru a veirifica ultimul bit. Daca este 0 sarim peste
cuvant (nu il concatenam) si daca este 1 folosim strcat pentru a-l concatena in
edi. Dupa aceasta parcurgere, in edi vor ajunge toate sirurile posibile de
concatenare. Vom calcula lungimea, pentru a o transmite ca parametru functiei
check_palindrom facuta anterior. Daca nu este palindrom stergem sirul si
continuam interarea. Daca este palindrom va trebui sa il determinam pe cel mai
lung, deci calculam si lungimea lui esi. Daca sirurile de la adresele edi si
esi sunt egale le vom compara lexicografic, astfel obtinand in esi adresa
sirului cerut in enunt. La final o punem canonic in eax, eliberam daca este
nevoie sirul edi si edi, si restauram valorile registrelor puse la inceputul
functiei.
