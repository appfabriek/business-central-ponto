# AGENTS.md — business-central-ponto

Per-tenant extensie voor Business Central online die banktransacties ophaalt via de Ponto API. Zie `README.md`
voor de werking en de installatie.

## Afspraken

- **Geen server ertussen.** Alles loopt vanuit AL rechtstreeks naar `https://api.myponto.com`.
- **Geen synchronisaties aanmaken** (`POST /synchronizations`) vanuit de taakwachtrij. Ponto staat die alleen toe
  met de gebruiker erbij en zijn echte IP-adres; anders kan Ponto de integratie blokkeren.
- **De client-secret** staat alleen in Isolated Storage (`DataScope::Company`), als `SecretText`. Toon hem nooit,
  log hem nooit, zet hem nooit in een veld of in git. Procedures die hem raken zijn `[NonDebuggable]`.
- **Teksten zijn Engels in de broncode,** vertaald in `Translations/*.xlf`: nl-NL/BE, de-DE/AT/CH, fr-FR/BE/CH, es-ES,
  da-DK, nb-NO en sv-SE. Voeg je een caption, tooltip of label toe, bouw dan (dat maakt de `.g.xlf`) en zet de
  vertaling in elk XLF-bestand, met `state="translated"`. De README en `app.json` zijn Engels.
- **Datums** rekent de extensie om naar de tijdzone van de bank (`Bank Time Zone`, uit Ponto's
  `/financial-institutions/{id}`), via `WindowsTimeZone` in codeunit Ponto Import.
- **Automatisch toepassen** na elk ophalen (instelling `Apply Automatically`) gebruikt Microsofts
  `Match Bank Pmt. Appl.`.`MatchNoOverwriteOfManualOrAccepted`, in een eigen transactie (codeunit Ponto Apply
  Account). De extensie boekt nooit.
- **ID-bereik** 50400–50449.

## Bouwen

Er is geen `bin/darwin/alc` meer in AL-extensie 30; gebruik `dotnet alc.dll`:

```bash
B=$(ls -d ~/.vscode/extensions/ms-dynamics-smb.al-*/bin | sort -V | tail -1)
dotnet "$B/alc.dll" /project:"$PWD" /packagecachepath:"$PWD/.alpackages" \
  /out:"$PWD/Appfabriek_Ponto Bank Feed for Business Central.app" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.CodeCop.dll" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.PerTenantExtensionCop.dll" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.UICop.dll"
```

Zet de symbolen (BC 27.3 of nieuwer) in `.alpackages`, bijvoorbeeld via *AL: Download symbols* in VS Code. Alleen de
AA0247-meldingen (namespaces) zijn verwacht; elke andere melding los je op.

## Publiceren

Test een nieuwe versie eerst in een BC-sandbox tegen de Ponto-sandbox: upload de `.app` in Extensiebeheer en zet
*HttpClient-aanvragen toestaan* aan. Verhoog bij elke upload het versienummer in `app.json`. Een release op GitHub
krijgt de `.app` in een zip (GitHub weigert `.app` als bijlage).

## Ponto API in het kort

- Token: `POST /oauth2/token`, form `grant_type=client_credentials`, `Authorization: Basic base64(id:secret)`.
  Token geldt ~30 minuten.
- Rekeningen: `GET /accounts` (attributes: `reference` = IBAN, `currentBalance`,
  `authorizationExpirationExpectedAt`, ...).
- Transacties: `GET /accounts/{id}/transactions?page[limit]=100`, volgende pagina via `links.next`.
- Documentatie: https://documentation.myponto.com/1/api/curl (een single-page app; lees hem in een browser).

## Bankenlijst

`BANKS.md` komt uit Ponto's openbare API. Werk hem bij met `python3 scripts/update-banks.py > BANKS.md` en pas de
tabel *Supported banks* in de README aan als een bekende bank van status verandert.
