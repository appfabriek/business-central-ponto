# Ponto Bank Feed for Business Central

**Free bank feed for Microsoft Dynamics 365 Business Central in Europe.** A free, open-source per-tenant extension
(PTE) that imports bank accounts, balances and transactions from European banks through
[Ponto](https://myponto.com) open banking (PSD2). They go straight into the standard **Payment Reconciliation
Journal**, where Business Central's own automatic matching does the rest. There is no middleware server: Business
Central talks to the Ponto API directly. The extension costs nothing; Ponto charges about €4 per bank account per
month ([Costs](#costs)).

[![License: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)
[![Latest release](https://img.shields.io/github/v/release/appfabriek/business-central-ponto)](https://github.com/appfabriek/business-central-ponto/releases/latest)
![Business Central 27+](https://img.shields.io/badge/Business%20Central-27%2B%20online-0078D4)

## In your language

| Language | Summary |
|---|---|
| **Nederlands** (NL, BE) | **Gratis bankkoppeling voor Business Central** (open source). Haalt banktransacties via Ponto (PSD2) automatisch op in het *dagboek betalingsreconciliatie*, bijvoorbeeld van Rabobank, ING, ABN AMRO, Knab, KBC en Belfius. De extensie is gratis; Ponto kost ca. €4 excl. btw per rekening per maand. Schermen in het Nederlands, Engels, Duits, Frans, Spaans, Deens, Noors en Zweeds. |
| **English** | **Free bank feed for Business Central** (open source). Imports bank transactions via Ponto (PSD2) into the *Payment Reconciliation Journal*. The extension is free; Ponto charges about €4 excl. VAT per account per month. UI in English, Dutch, German, French, Spanish, Danish, Norwegian and Swedish. |
| **Deutsch** (DE, AT, LU) | **Kostenlose Bankanbindung für Business Central** (Open Source). Ruft Kontoumsätze über Ponto (PSD2) automatisch in das *Zahlungsabstimmungs-Buch.-Blatt* ab, z. B. von Sparkassen. Die Erweiterung ist kostenlos; Ponto kostet ca. 4 € zzgl. MwSt. pro Konto und Monat. Oberfläche auf Deutsch, Englisch, Niederländisch, Französisch, Spanisch, Dänisch, Norwegisch und Schwedisch. |
| **Français** (FR, BE, LU) | **Connexion bancaire gratuite pour Business Central** (open source). Importe automatiquement les transactions bancaires via Ponto (DSP2/PSD2) dans la *feuille rapprochement bancaire*. L'extension est gratuite ; Ponto coûte environ 4 € HT par compte et par mois. Interface en français, anglais, néerlandais, allemand, espagnol, danois, norvégien et suédois. |
| **Italiano** (IT) | **Collegamento bancario gratuito per Business Central** (open source). Importa automaticamente i movimenti bancari tramite Ponto (PSD2) nella *registrazione riconciliazione pagamenti*. L'estensione è gratuita; Ponto costa circa 4 € + IVA per conto al mese. Interfaccia in inglese, olandese, tedesco, francese, spagnolo, danese, norvegese e svedese (italiano non ancora). |
| **Español** (ES) | **Conexión bancaria gratuita para Business Central** (código abierto). Importa automáticamente los movimientos bancarios mediante Ponto (DSP2/PSD2) en el *diario de conciliación de pagos*. La extensión es gratuita; Ponto cuesta unos 4 € + IVA por cuenta y mes. Interfaz en español, inglés, neerlandés, alemán, francés, danés, noruego y sueco. |
| **Dansk** (DK) | **Gratis bankintegration til Business Central** (open source). Henter banktransaktioner via Ponto (PSD2) automatisk ind i *betalingsudligningskladden*. Udvidelsen er gratis; Ponto koster ca. 4 € ekskl. moms pr. konto pr. måned. Danske banker er endnu beta eller eksperimentelle hos Ponto. Brugerflade på dansk. |
| **Norsk** (NO) | **Gratis bankintegrasjon for Business Central** (åpen kildekode). Henter banktransaksjoner via Ponto (PSD2) automatisk inn i *betalingsavstemmingskladden*. Utvidelsen er gratis; Ponto koster ca. 4 € eks. mva. per konto per måned. Norske banker er fortsatt beta eller eksperimentelle hos Ponto. Brukergrensesnitt på norsk. |
| **Svenska** (SE) | **Gratis bankkoppling för Business Central** (öppen källkod). Hämtar banktransaktioner via Ponto (PSD2) automatiskt till *betalningsavstämningsjournalen*. Tillägget är gratis; Ponto kostar ca 4 € exkl. moms per konto och månad. Svenska banker är ännu beta eller experimentella hos Ponto. Användargränssnitt på svenska. |

First check whether your bank works: see [Supported banks](#supported-banks).

## Why

Business Central's built-in bank feed (Envestnet Yodlee) is
[only supported in the United States and Canada](https://learn.microsoft.com/en-us/dynamics365/business-central/bank-how-setup-bank-statement-service).
In Europe you either download and import statement files (CAMT.053, CODA, MT940) by hand, or buy a commercial
banking app. This extension is a lightweight third option. It reads your transactions from Ponto, a licensed open
banking provider by Isabel Group that lists 1,860 banks and payment providers in 24 European countries. You only
pay for Ponto.

## Supported banks

The extension works with every bank that Ponto can read. Ponto rates each connection as **stable**, **beta** (works,
still being tested) or **experimental** (may not work yet). Most stable connections are in Germany, Belgium, the
Netherlands and France; elsewhere almost all banks are beta or experimental.

**[BANKS.md](BANKS.md)** has the complete list: 1,860 institutions in 24 countries, with BIC and status, generated
from Ponto's public API by `scripts/update-banks.py`. Status on 11 December 2026:

| Country | Well-known banks in Ponto |
|---|---|
| Netherlands | **Stable:** Rabobank, BNG Bank, KBC, Mollie. **Beta:** ABN AMRO, ASN Bank, DHB, Franx, Handelsbanken, ING, Knab, RegioBank, SNS Bank, Triodos, Van Lanschot |
| Belgium | **Stable:** KBC, CBC, Argenta, Rabobank, Deutsche Bank, Qonto. **Beta:** BNP Paribas Fortis, Belfius, ING, Crelan, Beobank, Fintro, Hello bank!, Keytrade, AION, Triodos, VDK, Europabank, Nagelmackers |
| Germany | **Stable:** Sparkassen (375), Landesbank Baden-Württemberg, NORD/LB, Bremer LB, Weberbank, Qonto. **Beta:** comdirect, ING DiBa, HVB. **Experimental:** Deutsche Bank, Commerzbank, Postbank, DKB, most Volksbanken and Raiffeisenbanken |
| France | **Stable:** La Banque Postale, LCL, BRED, KBC, Qonto. **Beta:** BNP Paribas, Crédit Agricole, Caisse d'Epargne, Crédit Mutuel, Banque Populaire, Société Générale, BBVA |
| Italy | **Stable:** Qonto. **Beta:** UniCredit, BPER, Banco BPM, Monte dei Paschi, Crédit Agricole Italia, ING. **Experimental:** Intesa Sanpaolo |
| Spain | **Stable:** Qonto. **Beta:** Santander, BBVA, CaixaBank, Sabadell, ING, Ibercaja, Kutxabank, Unicaja. **Experimental:** Bankinter |
| Other | Austria, Luxembourg, Denmark, Portugal, Sweden, Norway, Finland, the Baltics, Poland and more: see [BANKS.md](BANKS.md) |

Some banks appear more than once in BANKS.md (for example retail and business banking), with different statuses.
Using this extension with your bank in production? Please open an issue so others know it works.

## Features

- **Fetch accounts**: lists the bank accounts in your Ponto organisation and links each to the Business Central
  bank account with the same IBAN. Shows the current balance and when the bank consent expires; the date turns red
  within 14 days.
- **Fetch transactions**: adds new transactions as lines in the open Payment Reconciliation Journal of that bank
  account (it creates one if needed), with counterparty, remittance information and amount.
- **Apply automatically**: right after fetching, the extension runs Business Central's own *Apply Automatically*
  on the journal, so the matches with open customer, vendor and bank entries are ready when you open it.
  It also runs when nothing new came in, so an invoice posted since the last run can still match an earlier bank
  line. Applications you made or accepted yourself are kept. You review and post; the extension never posts. Turn it
  off with **Apply Automatically** on the setup page.
- **No duplicates**: every fetched transaction is logged, also after the journal is posted, so fetching again only
  adds new ones.
- **Nightly job**: a job queue entry fetches and applies all active accounts every morning at 06:00.
- **Read-only**: the extension never initiates payments and never triggers a bank synchronisation itself.
- **Per company**: each Business Central company has its own Ponto connection.

## How it works

```
Your bank --(PSD2 consent, synced by Ponto ~4x a day)--> Ponto --(HTTPS, OAuth2 client credentials)--> Business Central
```

1. **Ponto** holds the consent with your bank and pulls your transactions about four times a day.
2. **Business Central** signs in to the Ponto API (`https://api.myponto.com`) with the client ID and secret of a
   Ponto integration and **reads** accounts and transactions.
3. Ponto only allows a manual bank synchronisation while the user is present, so the extension never triggers one.
   The nightly job reads whatever Ponto synchronised last.
4. Ponto returns dates in UTC. The extension converts them to the bank's own time zone, which Ponto provides per
   bank (for example Europe/Helsinki), so the posting date matches your bank statement in every country.

## Requirements

- Business Central **online**, version **27 or later**.
- A [Ponto](https://myponto.com) account with your bank accounts linked, and an integration for your own use with
  **account information** only (no payments).
- Permission to upload extensions (*D365 Extension Mgt.* or *EXTEND. MGT. - ADMIN*).

## Costs

The extension is free (MIT). **Ponto** charges for account information: about **€4 excl. VAT per bank account per
integration per month**. The Ponto sandbox is free. Prices may change, so check the
[Ponto pricing page](https://myponto.com/en/pricing/customer-paying-model/). A bank account linked to two
integrations (for example this one and another accounting tool) is billed twice.

## Install

1. Download the zip from the [latest release](https://github.com/appfabriek/business-central-ponto/releases/latest)
   and unzip the `.app` file (GitHub does not accept `.app` attachments, hence the zip). The release notes list
   the SHA-256 checksum of the `.app`.
2. In Business Central, open **Extension Management** → **Manage** → **Upload Extension**, choose the `.app` file and
   **Deploy**.
3. Assign the permission set **PONTO** to the users who fetch accounts or transactions, and to the user who runs
   the job queue. These users also need the usual permissions for the payment reconciliation journal.
4. In **Extension Management**, select the extension → **Configure** → turn on **Allow HttpClient Requests**.
   Outbound HTTP calls are blocked per extension by default, for example in sandboxes
   ([Microsoft Learn](https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/administration/environment-types)).

## Set up (per company)

> The user interface follows your Business Central language: English, Dutch, German, French, Spanish, Danish,
> Norwegian or Swedish. Other languages show English.

1. **In Ponto** (myponto.com): link your bank accounts. Under *Integrations*, create an integration for your own
   use with account information only and select the accounts. Note the **client ID**; the **client secret** is
   shown only once.
2. **In Business Central**, search for **Ponto Setup**:
   - Enter the **Client ID**.
   - Choose **Set client secret** and paste the secret. It is masked and never shown again.
   - Set the **default fetch-from date**: the first day that is not yet in Business Central.
   - Leave **Apply Automatically** on if you want the new transactions matched right after fetching.
   - Choose **Test connection**, then **Fetch accounts**.
3. In **Ponto Accounts**: check the linked bank account, turn on **Active** and choose **Fetch Transactions** (under the *…* menu).
4. On the setup page, choose **Schedule nightly job**.

When the **consent expires** column turns red, renew the consent in Ponto. Banks require re-authorisation every
180 days.

To try it without real money: turn on *Sandbox* in the Ponto dashboard, link the test bank and create a sandbox
integration. Use a Business Central sandbox for that.

## Security & privacy

| Question | Answer |
|---|---|
| Which servers does it talk to? | Only `https://api.myponto.com`. No middleware, no telemetry, no server run by the maintainers. |
| What is sent? | The client ID and secret to obtain an access token, then read requests for accounts and transactions. Nothing else from Business Central leaves the tenant. |
| What is stored in Business Central? | Ponto account data (IBAN, balance, consent expiry), a log of fetched transactions, and journal lines. |
| Where is the client secret? | Encrypted in Business Central **Isolated Storage**, per company. It is handled as `SecretText` in `[NonDebuggable]` code and never shown in the UI. |
| Which permissions? | Permission set `PONTO`: only the extension's own tables, pages and codeunits. |
| Can it move money? | No. It only reads. Create the Ponto integration with account information only. |
| Can I inspect the code? | Yes: this repository, and in Business Central itself, because debugging and source download are allowed in `app.json`. |
| Object IDs | 50400–50449. Check for conflicts with your other per-tenant extensions. |

Found a security problem? See [SECURITY.md](SECURITY.md).

## Tested

Business Central 29.1 sandbox (CRONUS NL) against the Ponto sandbox:

- **Test connection** works, and a wrong client ID shows Ponto's 401 error in readable form.
- **Fetch accounts** returns the test accounts with balance and consent expiry.
- **Fetch transactions** puts all 12 test transactions of each account in the Payment Reconciliation Journal, with
  the same dates as the Ponto dashboard. Fetching again adds 0.

Ponto labels many banks as *beta*: check your bank in [BANKS.md](BANKS.md).

## Limitations

- Account information only: no payments or direct debits.
- UI in eight languages; others fall back to English (translations welcome, see [Contributing](#contributing)).
- Built for and tested on Business Central online; on-premises is untested.
- Freshness depends on Ponto's own synchronisation schedule. The extension never forces a bank refresh.
- One Ponto integration per Business Central company.

## Troubleshooting

| Symptom | Cause / fix |
|---|---|
| *The request was blocked by the runtime to prevent accidental use of production services* | Turn on **Allow HttpClient Requests** for this extension ([Install](#install), step 4). |
| 401 from Ponto | Wrong client ID or secret, or a sandbox integration used against live data (or the other way round). |
| No new transactions | Ponto has not synchronised yet, or the bank consent has expired. Check the consent date. |
| Nightly job not running after copying production to a sandbox | Business Central stops job queue entries in copied environments. Restart the job queue entry. |

## Uninstall

1. Delete the job queue entry created by **Schedule nightly job**.
2. In **Extension Management**, uninstall the extension. Turn on **Delete Extension Data** if you also want to remove
   its data ([Microsoft Learn](https://learn.microsoft.com/en-us/dynamics365/business-central/ui-extensions-install-uninstall)).
3. In Ponto, delete the integration so the client secret can no longer be used.

Posted journal lines and bank ledger entries are standard Business Central data and stay.

## Alternatives

- **Built-in file import**: SEPA CAMT (all countries), CODA (Belgium), Rabobank formats (Netherlands). Free, but
  manual.
- **Commercial banking apps on Microsoft Marketplace**: these add payments, more banks or providers, vendor support
  and translated screens.

This extension suits companies that only need to read transactions, want no extra vendor in between, and are happy
to install a per-tenant extension themselves.

## Build from source

Requires the AL compiler (VS Code AL extension) and symbols for Business Central 27 or later in `.alpackages`
(not in git; use *AL: Download symbols*).

```bash
B=$(ls -d ~/.vscode/extensions/ms-dynamics-smb.al-*/bin | sort -V | tail -1)
dotnet "$B/alc.dll" /project:"$PWD" /packagecachepath:"$PWD/.alpackages" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.CodeCop.dll" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.PerTenantExtensionCop.dll" \
  /analyzer:"$B/Microsoft.Dynamics.Nav.UICop.dll"
```

<details>
<summary>Objects</summary>

| Object | Purpose |
|---|---|
| table/page 50400 `Ponto Setup` | client ID, API address, default start date; secret in Isolated Storage |
| page 50402 `Ponto Secret Dialog` | masked input of the secret |
| table/page 50401 `Ponto Account` | Ponto accounts, link to bank account, consent expiry |
| table 50402 `Ponto Transaction`, page 50403 | log of fetched transactions |
| codeunit 50400 `Ponto API` | token and GET requests |
| codeunit 50401 `Ponto Import` | fetch accounts and transactions, schedule job |
| codeunit 50402 `Ponto Job` | job queue entry point |
| codeunit 50403 `Ponto Import Account` | fetch one account in its own transaction |
| codeunit 50404 `Ponto Apply Account` | apply one account automatically in its own transaction |
| permission set 50400 `PONTO` | permissions on the objects above |

</details>

## Contributing

Issues and pull requests are welcome. Most wanted: **translations** into more languages (copy an XLF file in `Translations/`),
and reports of banks that do or don't work. Never post client secrets, IBANs or bank data in issues.

## License & disclaimer

[MIT](LICENSE). Provided as is, without warranty: always review your bank reconciliation before posting.
Not affiliated with or endorsed by Isabel Group (Ponto) or Microsoft. *Ponto*, *Microsoft Dynamics 365* and
*Business Central* are trademarks of their respective owners.
