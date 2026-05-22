# A7 KS izveštaj - korisnička dokumentacija

## 1. Namena dokumenta

Ovaj dokument opisuje način rada sa A7 KS izveštajem u Report Editoru.
Dokument je namenjen poslovnim korisnicima, administratorima parametara i korisnicima koji pripremaju, kontrolišu i šalju A7 izveštaj prema Narodnoj banci Srbije.

A7 KS izveštaj se koristi za izveštavanje o kamatnim stopama na kredite i depozite banaka, u skladu sa novom NBS metodologijom.

## 2. Osnovni pojmovi

| Pojam | Opis |
| --- | --- |
| A7 šifra | Konačna šifra izveštajnog sloga. Sastoji se od 49 karaktera i formira se od 30 obeležja. |
| Obeležje | Element koji učestvuje u formiranju A7 šifre, na primer vrsta instrumenta, valuta, sektor, ročnost. |
| ORIG vrednost | Originalna vrednost iz izvornog sistema ili DWH-a pre mapiranja u A7 šifru. |
| A7 analitika | Detaljni prikaz podataka po partiji/ugovoru pre agregiranja u konačan izveštaj. |
| Map Report | Parametrizacioni ekran za održavanje pravila mapiranja. |
| Data Domain | Parametrizacioni skup šifarnika, pravila ili dozvoljenih vrednosti. |
| Forsiranje obeležja | Ručna izmena izračunate vrednosti obeležja za potrebe izveštavanja. |
| Validacija | Kontrola ispravnosti podataka pre generisanja izveštaja i XML fajla. |
| Novi poslovi | Krediti i depoziti koji se za potrebe A7 izveštaja tretiraju kao novo ugovoreni ili ponovno ugovoreni poslovi. |
| Postojeći poslovi | Aktivni poslovi koji se izveštavaju kao postojeći poslovi. |

## 3. Korisničke uloge

### 3.1 Poslovni korisnik

Poslovni korisnik:

- pregleda A7 analitiku;
- proverava izračunata obeležja;
- pregleda validacione greške;
- priprema podatke za korekciju;
- generiše agregirani A7 izveštaj;
- generiše XML fajl.

### 3.2 Administrator parametara

Administrator parametara:

- održava Map Report-e;
- održava interne šifarnike i mapiranja;
- održava pravila za forsiranje obeležja;
- proverava važenje parametara po izveštajnom datumu.

### 3.3 Kontrolor izveštaja

Kontrolor:

- proverava zbirne vrednosti;
- proverava validacione izveštaje;
- potvrđuje da je izveštaj spreman za slanje;
- arhivira verziju izveštaja i XML fajl.

## 4. Preduslovi za rad

Pre generisanja A7 izveštaja potrebno je da budu završene sledeće aktivnosti:

1. DWH obrada za izveštajni mesec.
2. Učitana mesečna SSKR analitika.
3. Učitani dodatni podaci za nove poslove koji ne postoje u SSKR analitici.
4. Ažurirani A7 šifarnici.
5. Ažurirana mapa konta i vrste instrumenta.
6. Ažurirane klasifikacije:
   - sektorska struktura za A7;
   - oblast delatnosti;
   - regionalna podela, ako se ne vodi direktno u sistemu;
   - flag za prvi/aktivni stambeni kredit.
7. Uneta sva potrebna forsiranja obeležja, ako postoje.
8. Potvrđeno da su parametri aktivni za izveštajni datum.

## 5. Pregled A7 procesa

A7 proces se sastoji od sledećih koraka:

1. Priprema parametara.
2. Učitavanje izvora iz DWH-a.
3. Formiranje A7 analitike.
4. Mapiranje i šifriranje 30 obeležja.
5. Primena forsiranja.
6. Formiranje A7 šifre.
7. Pokretanje validacija.
8. Ispravka grešaka ili dopuna parametara.
9. Agregiranje podataka.
10. Generisanje izveštaja u Report Editoru.
11. Generisanje XML fajla.
12. Arhiviranje konačne verzije.

## 6. Priprema parametara

### 6.1 Mapa konta i vrste instrumenta

Mapa konta određuje koji podaci ulaze u A7 analitiku i kojoj vrsti instrumenta pripadaju.

U mapi se održavaju:

- konto ili grupa konta;
- analitički konto, ako se koristi;
- SSKR obeležja, na primer VP i IR;
- A7 vrsta instrumenta;
- datum početka važenja;
- datum završetka važenja;
- indikator aktivnosti.

Korisnik treba da proveri:

- da li su sva relevantna konta obuhvaćena;
- da li za isti period postoji samo jedno aktivno pravilo za isti opseg;
- da li je vrsta instrumenta pravilno dodeljena;
- da li su nova konta banke dodata u mapu.

### 6.2 Matrica obaveznosti obeležja

Matrica obaveznosti definiše koja obeležja se popunjavaju za određenu kombinaciju:

- vrsta izveštaja;
- vrsta instrumenta;
- A7 obeležje.

Vrednost u matrici može označiti da je obeležje:

- obavezno;
- opciono;
- neprimenljivo.

Korisnik ne treba ručno da formira A7 šifru. Sistem koristi matricu i sam određuje koja obeležja se popunjavaju.

### 6.3 Interna mapiranja banke

Za pojedina obeležja A7 izveštaja podatak se ne može uvek direktno preuzeti iz SSKR-a. Tada banka održava interna mapiranja.

Tipični primeri su:

- vrsta stambenog kredita;
- prvi stambeni kredit;
- vrsta potrošačkog kredita;
- vrsta ostalih kredita i drugih plasmana;
- online proizvodi;
- osobine kredita;
- održivo finansiranje;
- izvor finansiranja;
- regionalna podela;
- najava otkaznog roka;
- problematični kredit;
- vrsta ugovora;
- podvrsta ugovora.

## 7. Formiranje A7 analitike

### 7.1 Pokretanje obrade

U Report Editoru izabrati:

```text
A7 KS izveštaj > Obrada > Formiranje analitike
```

Zatim uneti:

- izveštajni datum;
- vrstu izveštaja, ako se obrada pokreće odvojeno;
- organizacionu jedinicu, ako je primenljivo;
- opciju za ponovno formiranje analitike, ako je potrebno.

Nakon pokretanja obrade sistem:

1. čita podatke iz DWH-a;
2. proverava mapu konta;
3. određuje vrstu instrumenta;
4. popunjava A7 obeležja;
5. upisuje originalne vrednosti;
6. primenjuje forsiranja;
7. formira A7 šifru;
8. pokreće osnovne validacije.

### 7.2 Pregled analitike

Analitika prikazuje detaljne podatke po partiji ili ugovoru.

Najvažnije kolone su:

- izveštajni datum;
- partija;
- klijent;
- konto;
- valuta;
- iznos;
- nominalna kamatna stopa;
- efektivna kamatna stopa;
- kamatna marža;
- AUKS/UDEKS;
- vrsta izveštaja;
- vrsta instrumenta;
- A7 šifra;
- status validacije.

Za svako obeležje postoje dve vrednosti:

- izračunata A7 vrednost;
- originalna ORIG vrednost.

Primer:

| Kolona | Opis |
| --- | --- |
| Valuta | A7 oznaka valute. |
| Valuta_ORIG | Originalna valuta ili SSKR oznaka iz izvora. |
| Vrsta_instrumenta | A7 oznaka vrste instrumenta. |
| Vrsta_instrumenta_ORIG | Konto, SSKR VP/IR ili drugi izvor iz kog je vrednost izvedena. |

## 8. Obeležja A7 šifre

A7 šifra se formira od sledećih obeležja:

1. vrsta izveštaja;
2. vrsta instrumenta;
3. sektorska struktura;
4. valuta;
5. valutni rizik;
6. kamatni rizik - vrsta referentne kamatne stope;
7. ugovorena ročnost;
8. vrsta stambenih kredita;
9. prvi stambeni kredit;
10. vrsta potrošačkih kredita;
11. vrsta ostalih kredita i drugih plasmana;
12. vrsta kreditiranja;
13. online proizvodi;
14. osobine kredita;
15. vrsta kamatne stope;
16. veličina pravnog lica;
17. povezanost lica;
18. održivo finansiranje;
19. izvor finansiranja;
20. oblast delatnosti;
21. sredstvo obezbeđenja;
22. regionalna podela;
23. najava otkaznog roka;
24. promenljivost kamatne stope;
25. problematični kredit;
26. IPFKS;
27. veličina kredita;
28. vrsta ugovora;
29. podvrsta ugovora;
30. zatezna kamata.

Sistem proverava svako obeležje prema matrici NBS. Ako obeležje nije primenljivo za određeni slog, korisnik ne treba ručno da ga popunjava.

## 9. Forsiranje obeležja

### 9.1 Kada se koristi forsiranje

Forsiranje se koristi izuzetno, kada:

- podatak u izvornom sistemu nije ispravan;
- nije moguće izvršiti korekciju u Core sistemu pre roka za izveštavanje;
- banka nema sistemski izvor za određeno obeležje;
- potrebno je privremeno uskladiti podatak sa poslovnom odlukom.

Forsiranje ne menja izvorni podatak u Core sistemu ili DWH-u. Forsiranje utiče samo na A7 izveštaj.

### 9.2 Unos forsiranja

U Report Editoru izabrati:

```text
A7 KS izveštaj > Parametri > Forsiranje obeležja
```

Uneti:

- izveštajni datum ili period važenja;
- partiju ili ugovor;
- obeležje koje se forsira;
- novu A7 vrednost;
- razlog forsiranja;
- status aktivnosti.

Preporuka je da razlog forsiranja bude jasan i proverljiv.

Primer:

```text
Partija: 123456789
Obeležje: Regionalna podela
Forsirana vrednost: 2
Razlog: Ispravljena adresa sedišta klijenta za izveštajni mesec.
```

### 9.3 Kontrola forsiranja

Nakon unosa forsiranja potrebno je:

1. ponovo formirati A7 analitiku ili primeniti forsiranja;
2. proveriti kolonu sa originalnom vrednošću;
3. proveriti kolonu sa konačnom A7 vrednošću;
4. pokrenuti validacije.

## 10. Validacije

### 10.1 Pokretanje validacija

U Report Editoru izabrati:

```text
A7 KS izveštaj > Kontrole > Pokreni validacije
```

Uneti izveštajni datum i potvrditi pokretanje.

### 10.2 Tipovi validacionih grešaka

Validacije mogu vratiti:

| Tip | Opis |
| --- | --- |
| Greška | Izveštaj nije spreman za slanje dok se greška ne ispravi. |
| Upozorenje | Potrebna je poslovna provera, ali slog može ostati u izveštaju ako je podatak opravdan. |
| Informacija | Obaveštenje za korisnika, bez blokade izveštaja. |

### 10.3 Najčešće validacije

Sistem proverava:

- da li A7 šifra ima 49 karaktera;
- da li su obavezna obeležja popunjena;
- da li vrednosti postoje u A7 šifarnicima;
- da li je obeležje dozvoljeno za vrstu instrumenta;
- da li je obeležje dozvoljeno za vrstu izveštaja;
- da li je valutni rizik popunjen samo kada je valuta RSD;
- da li je najava otkaznog roka popunjena samo za depozite sa otkaznim rokom;
- da li je prvi stambeni kredit popunjen samo za odgovarajuće nove stambene kredite;
- da li je IPFKS popunjen samo za odgovarajuće nove poslove;
- da li su vrsta ugovora i podvrsta ugovora popunjene za nove poslove;
- da li postoje nepoznate vrednosti sektora, delatnosti ili regiona;
- da li su kamatne stope i iznosi popunjeni u skladu sa pravilima izveštaja.

### 10.4 Rešavanje validacionih grešaka

Korisnik treba da postupi sledećim redom:

1. Otvoriti listu grešaka.
2. Filtrirati greške po tipu, obeležju ili vrsti instrumenta.
3. Proveriti originalnu vrednost u analitici.
4. Proveriti da li postoji odgovarajuće mapiranje.
5. Ako mapiranje ne postoji, dopuniti parametre.
6. Ako je izvorni podatak pogrešan, inicirati korekciju u izvornom sistemu.
7. Ako korekcija nije moguća u roku, uneti forsiranje.
8. Ponovo pokrenuti obradu i validacije.

## 11. Agregirani A7 izveštaj

Nakon uspešne validacije analitike, korisnik pokreće agregiranje.

U Report Editoru izabrati:

```text
A7 KS izveštaj > Obrada > Formiranje izveštaja
```

Sistem grupiše podatke po A7 šifri i računa:

- iznos;
- AUKS/UDEKS;
- nominalnu kamatnu stopu;
- efektivnu kamatnu stopu;
- kamatnu maržu;
- broj slogova u analitici.

Korisnik treba da proveri:

- ukupan iznos po vrsti instrumenta;
- broj slogova;
- neočekivane A7 šifre;
- ekstremne vrednosti kamatnih stopa;
- da li postoje slogovi sa nulom gde se očekuje iznos.

## 12. EKS za nove poslove

Kod novih poslova EKS se prikazuje za kredite sektora stanovništva za propisane vrste instrumenata.

Posebno proveriti:

- potrošačke kredite;
- gotovinske kredite;
- kredite za likvidnost i obrtna sredstva;
- kredite za uvoz;
- kredite za izvoz;
- investicione kredite;
- stambene kredite;
- ostale kredite;
- druge plasmane;
- dug po kreditnim karticama.

Za postojeće poslove dodatno proveriti EKS kod dozvoljenih prekoračenja.

Ako EKS nedostaje, korisnik treba da proveri:

1. da li je slog u odgovarajućem sektoru;
2. da li je vrsta instrumenta pravilno određena;
3. da li izvorni sistem šalje EKS;
4. da li postoji validaciona greška.

## 13. Generisanje XML fajla

Kada su validacije uspešne i agregirani izveštaj potvrđen, korisnik generiše XML fajl.

U Report Editoru izabrati:

```text
A7 KS izveštaj > Izvoz > Generiši XML
```

Uneti:

- izveštajni datum;
- verziju izveštaja, ako sistem podržava verzionisanje;
- lokaciju za čuvanje fajla.

Pre slanja XML fajla potrebno je proveriti:

- da li XML sadrži sve očekivane A7 šifre;
- da li su iznosi usaglašeni sa agregiranim izveštajem;
- da li je format decimalnih vrednosti ispravan;
- da li je XML prošao tehničku validaciju;
- da li je generisana konačna verzija, a ne test verzija.

## 14. Arhiviranje

Za svaki izveštajni mesec preporučuje se arhiviranje:

- A7 analitike;
- liste validacionih grešaka i načina rešavanja;
- liste forsiranih obeležja;
- agregiranog A7 izveštaja;
- generisanog XML fajla;
- potvrde o slanju ili prihvatanju fajla, ako postoji.

## 15. Najčešći problemi i rešenja

### 15.1 Slog nije ušao u A7 analitiku

Proveriti:

- da li konto postoji u mapi konta;
- da li je mapiranje aktivno za izveštajni datum;
- da li su SSKR obeležja pravilno popunjena;
- da li slog postoji u DWH izvoru.

### 15.2 Vrsta instrumenta je pogrešna

Proveriti:

- mapu konta;
- SSKR VP/IR obeležja;
- prioritet pravila u Map Reportu;
- da li postoji preklapanje pravila.

### 15.3 Nedostaje sektorska struktura

Proveriti:

- da li je klijent učitan u A7 sektorsku klasifikaciju;
- da li je šifarnik ažuran;
- da li postoji važeći zapis za izveštajni datum.

### 15.4 Nedostaje oblast delatnosti

Proveriti:

- da li je banka učitala novu NBS klasifikaciju delatnosti;
- da li klijent ima dodeljenu delatnost;
- da li je vrednost iz šifarnika važeća.

### 15.5 A7 šifra nema 49 karaktera

Proveriti:

- da li su sva obavezna obeležja popunjena;
- da li neko obeležje ima pogrešnu dužinu;
- da li je struktura šifre ispravno parametrizovana;
- da li je primenjeno neispravno forsiranje.

### 15.6 XML ne prolazi tehničku kontrolu

Proveriti:

- da li su validacije završene bez grešaka;
- da li su decimalni formati ispravni;
- da li postoje nedozvoljeni karakteri;
- da li su obavezni XML tagovi popunjeni;
- da li je korišćena ispravna verzija XML šeme.

## 16. Preporučeni operativni redosled

Za svaki izveštajni mesec preporučuje se sledeći redosled:

1. Završiti DWH i SSKR obradu.
2. Proveriti da li su učitani novi A7 šifarnici.
3. Proveriti Map Report za konta i instrumente.
4. Učitati dodatne klasifikacije banke.
5. Formirati A7 analitiku.
6. Pregledati osnovne kontrole obuhvata.
7. Pokrenuti validacije.
8. Ispraviti parametre, izvorne podatke ili uneti forsiranja.
9. Ponoviti validacije.
10. Formirati agregirani A7 izveštaj.
11. Poslovno proveriti zbirne vrednosti.
12. Generisati XML.
13. Arhivirati konačne fajlove.

## 17. Kontrolna lista pre slanja

Pre slanja A7 izveštaja proveriti:

- [ ] DWH obrada je završena.
- [ ] SSKR analitika je učitana.
- [ ] Novi poslovi su učitani.
- [ ] Mapa konta je ažurna.
- [ ] Sektorska struktura je ažurna.
- [ ] Oblast delatnosti je ažurna.
- [ ] Sva potrebna interna mapiranja su ažurna.
- [ ] Forsiranja su uneta i dokumentovana.
- [ ] Validacije nemaju blokirajuće greške.
- [ ] Agregirani izveštaj je formiran.
- [ ] Ukupni iznosi su provereni.
- [ ] Kamatne stope su proverene.
- [ ] XML fajl je generisan.
- [ ] XML fajl je tehnički proveren.
- [ ] Konačna verzija je arhivirana.

## 18. Napomene za korisnike

- A7 šifru ne treba ručno unositi. Sistem je formira na osnovu obeležja i pravila.
- Ako podatak nije ispravan, prvo treba proveriti izvorni sistem i mapiranje.
- Forsiranje treba koristiti samo kada korekcija izvornog podatka nije moguća u roku.
- Svako forsiranje mora imati obrazloženje.
- Posle svake promene parametara potrebno je ponovo pokrenuti obradu ili validaciju.
- XML treba generisati tek kada analitika i agregirani izveštaj nemaju blokirajuće greške.
