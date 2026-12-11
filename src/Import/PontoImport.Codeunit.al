codeunit 50401 "Ponto Import"
{
    // Haalt rekeningen en transacties op bij Ponto en zet nieuwe transacties in het
    // betalingsreconciliatiedagboek (Bank Acc. Reconciliation, soort Betalingstoepassing).
    // Maakt nooit een synchronisatie aan: Ponto staat dat alleen toe als de gebruiker erbij is.

    var
        PontoApi: Codeunit "Ponto API";
        NoBankAccountErr: Label 'First link a bank account to Ponto account %1.', Comment = '%1 = IBAN';
        ApplyFailedErr: Label 'The transactions were fetched, but applying them automatically failed: %1', Comment = '%1 = error message';
        NoFromDateErr: Label 'First fill in "Fetch From" on Ponto account %1, or a default date in the Ponto setup.', Comment = '%1 = IBAN';
        MaxPagesTok: Label '200', Locked = true;
        DefaultTimeZoneTok: Label 'W. Europe Standard Time', Locked = true;

    procedure RefreshAccounts()
    var
        Response: JsonObject;
        Data: JsonToken;
        Item: JsonToken;
        NextUrl: Text;
    begin
        NextUrl := '/accounts?page%5Blimit%5D=100';
        repeat
            Response := PontoApi.GetJson(NextUrl);
            if Response.Get('data', Data) then
                foreach Item in Data.AsArray() do
                    UpsertAccount(Item.AsObject());
            NextUrl := GetNextLink(Response);
        until NextUrl = '';
    end;

    /// <summary>Haalt de nieuwe transacties van één rekening op. Geeft het aantal nieuwe transacties terug.</summary>
    procedure ImportTransactions(var PontoAccount: Record "Ponto Account") NewCount: Integer
    var
        PontoSetup: Record "Ponto Setup";
        BankAccRec: Record "Bank Acc. Reconciliation";
        Response: JsonObject;
        Data: JsonToken;
        Item: JsonToken;
        NextUrl: Text;
        FromDate: Date;
        PageHadNewerItems: Boolean;
        PageCount: Integer;
        MaxPages: Integer;
        TxDate: Date;
        Attributes: JsonObject;
        TimeZoneId: Text;
    begin
        if PontoAccount."Bank Account No." = '' then
            Error(NoBankAccountErr, PontoAccount.IBAN);
        FromDate := PontoAccount."Import From Date";
        if FromDate = 0D then begin
            PontoSetup.GetRecordOnce();
            FromDate := PontoSetup."Default Import From";
        end;
        if FromDate = 0D then
            Error(NoFromDateErr, PontoAccount.IBAN);
        Evaluate(MaxPages, MaxPagesTok);
        TimeZoneId := WindowsTimeZone(PontoAccount."Bank Time Zone");

        // Ponto geeft de transacties van nieuw naar oud. Stop zodra een hele pagina ouder is dan de startdatum.
        NextUrl := '/accounts/' + PontoAccount."Ponto Account Id" + '/transactions?page%5Blimit%5D=100';
        repeat
            Response := PontoApi.GetJson(NextUrl);
            PageHadNewerItems := false;
            if Response.Get('data', Data) then
                foreach Item in Data.AsArray() do begin
                    // De velden van een transactie staan in "attributes", niet in het item zelf.
                    Attributes := GetObject(Item.AsObject(), 'attributes');
                    TxDate := GetDate(Attributes, 'executionDate', TimeZoneId);
                    if TxDate = 0D then
                        TxDate := GetDate(Attributes, 'valueDate', TimeZoneId);
                    if TxDate >= FromDate then begin
                        PageHadNewerItems := true;
                        if InsertTransaction(PontoAccount, Item.AsObject(), TxDate, BankAccRec) then
                            NewCount += 1;
                    end;
                end;
            PageCount += 1;
            NextUrl := GetNextLink(Response);
        until (NextUrl = '') or (not PageHadNewerItems) or (PageCount >= MaxPages);

        PontoAccount."Last Import At" := CurrentDateTime();
        PontoAccount."Last Import Count" := NewCount;
        PontoAccount."Last Error" := '';
        PontoAccount.Modify();
    end;

    /// <summary>Haalt alle actieve, gekoppelde rekeningen op. Een fout bij één rekening stopt de andere niet.</summary>
    procedure ImportAllAccounts()
    var
        PontoAccount: Record "Ponto Account";
        ErrorText: Text;
    begin
        // Eerst rekeningen bijwerken (saldo, vervaldatum toestemming). Mislukt dat, dan toch de transacties proberen.
        if not TryRefreshAccounts() then;
        Commit();

        PontoAccount.SetRange(Enabled, true);
        PontoAccount.SetFilter("Bank Account No.", '<>%1', '');
        if PontoAccount.FindSet() then
            repeat
                ClearLastError();
                if not Codeunit.Run(Codeunit::"Ponto Import Account", PontoAccount) then begin
                    ErrorText := GetLastErrorText();
                    PontoAccount.Get(PontoAccount."Ponto Account Id");
                    PontoAccount."Last Error" := CopyStr(ErrorText, 1, MaxStrLen(PontoAccount."Last Error"));
                    PontoAccount.Modify();
                end;
                Commit();

                // Afletteren in een eigen transactie: mislukt het, dan blijven de opgehaalde regels staan.
                // Ook zonder nieuwe transacties: een factuur die sinds gisteren is geboekt, kan nu wel passen.
                PontoAccount.Get(PontoAccount."Ponto Account Id");
                if PontoAccount."Last Error" = '' then begin
                    ClearLastError();
                    if not Codeunit.Run(Codeunit::"Ponto Apply Account", PontoAccount) then begin
                        ErrorText := StrSubstNo(ApplyFailedErr, GetLastErrorText());
                        PontoAccount.Get(PontoAccount."Ponto Account Id");
                        PontoAccount."Last Error" := CopyStr(ErrorText, 1, MaxStrLen(PontoAccount."Last Error"));
                        PontoAccount.Modify();
                    end;
                    Commit();
                end;
            until PontoAccount.Next() = 0;
    end;

    /// <summary>
    /// Lettert het open betalingsreconciliatiedagboek van de rekening automatisch af, zoals de actie Automatisch
    /// toepassen. Afletteringen die de gebruiker zelf maakte of accepteerde, blijven staan. Boeken gebeurt niet.
    /// </summary>
    procedure ApplyAutomatically(PontoAccount: Record "Ponto Account")
    var
        PontoSetup: Record "Ponto Setup";
        BankAccRec: Record "Bank Acc. Reconciliation";
        MatchBankPmtAppl: Codeunit "Match Bank Pmt. Appl.";
    begin
        PontoSetup.GetRecordOnce();
        if not PontoSetup."Apply Automatically" then
            exit;
        if PontoAccount."Bank Account No." = '' then
            exit;
        BankAccRec.SetRange("Statement Type", BankAccRec."Statement Type"::"Payment Application");
        BankAccRec.SetRange("Bank Account No.", PontoAccount."Bank Account No.");
        if not BankAccRec.FindLast() then
            exit;
        MatchBankPmtAppl.MatchNoOverwriteOfManualOrAccepted(BankAccRec);
    end;

    procedure ScheduleNightlyJob()
    var
        JobQueueEntry: Record "Job Queue Entry";
        ExistsMsg: Label 'A job queue entry for Ponto already exists.';
        CreatedMsg: Label 'The job is scheduled: the transactions are fetched every morning at 06:00.';
        DescriptionTxt: Label 'Ponto: fetch bank transactions';
    begin
        JobQueueEntry.SetRange("Object Type to Run", JobQueueEntry."Object Type to Run"::Codeunit);
        JobQueueEntry.SetRange("Object ID to Run", Codeunit::"Ponto Job");
        if not JobQueueEntry.IsEmpty() then begin
            Message(ExistsMsg);
            exit;
        end;

        JobQueueEntry.Init();
        JobQueueEntry."Object Type to Run" := JobQueueEntry."Object Type to Run"::Codeunit;
        JobQueueEntry."Object ID to Run" := Codeunit::"Ponto Job";
        JobQueueEntry.Description := DescriptionTxt;
        JobQueueEntry."Recurring Job" := true;
        JobQueueEntry."Run on Mondays" := true;
        JobQueueEntry."Run on Tuesdays" := true;
        JobQueueEntry."Run on Wednesdays" := true;
        JobQueueEntry."Run on Thursdays" := true;
        JobQueueEntry."Run on Fridays" := true;
        JobQueueEntry."Run on Saturdays" := true;
        JobQueueEntry."Run on Sundays" := true;
        JobQueueEntry."Starting Time" := 060000T;
        JobQueueEntry."Earliest Start Date/Time" := CreateDateTime(Today() + 1, 060000T);
        JobQueueEntry."Maximum No. of Attempts to Run" := 3;
        JobQueueEntry."Rerun Delay (sec.)" := 1800;
        Codeunit.Run(Codeunit::"Job Queue - Enqueue", JobQueueEntry);
        Message(CreatedMsg);
    end;

    [TryFunction]
    local procedure TryRefreshAccounts()
    begin
        RefreshAccounts();
    end;

    local procedure UpsertAccount(Item: JsonObject)
    var
        PontoAccount: Record "Ponto Account";
        Attributes: JsonObject;
        AccountId: Text;
        InstitutionId: Text;
        BankTimeZone: Text;
        IsNew: Boolean;
    begin
        AccountId := GetText(Item, 'id');
        if AccountId = '' then
            exit;
        Attributes := GetObject(Item, 'attributes');

        IsNew := not PontoAccount.Get(AccountId);
        if IsNew then begin
            PontoAccount.Init();
            PontoAccount."Ponto Account Id" := CopyStr(AccountId, 1, MaxStrLen(PontoAccount."Ponto Account Id"));
        end;
        PontoAccount.IBAN := CopyStr(GetText(Attributes, 'reference'), 1, MaxStrLen(PontoAccount.IBAN));
        PontoAccount.Description := CopyStr(GetText(Attributes, 'description'), 1, MaxStrLen(PontoAccount.Description));
        PontoAccount."Holder Name" := CopyStr(GetText(Attributes, 'holderName'), 1, MaxStrLen(PontoAccount."Holder Name"));
        PontoAccount."Currency Code" := CopyStr(GetText(Attributes, 'currency'), 1, MaxStrLen(PontoAccount."Currency Code"));
        PontoAccount."Current Balance" := GetDecimal(Attributes, 'currentBalance');
        PontoAccount."Authorization Expires At" := GetDateTime(Attributes, 'authorizationExpirationExpectedAt');
        PontoAccount."Last Synchronized At" := GetLatestSynchronization(Item);

        // De tijdzone van de bank bepaalt de boekdatum. Vraag hem alleen op bij een nieuwe of andere bank.
        InstitutionId := GetText(GetObject(GetObject(GetObject(Item, 'relationships'), 'financialInstitution'), 'data'), 'id');
        if (InstitutionId <> '') and
           ((InstitutionId <> PontoAccount."Financial Institution Id") or (PontoAccount."Bank Time Zone" = ''))
        then
            if TryGetBankTimeZone(InstitutionId, BankTimeZone) then begin
                PontoAccount."Financial Institution Id" := CopyStr(InstitutionId, 1, MaxStrLen(PontoAccount."Financial Institution Id"));
                PontoAccount."Bank Time Zone" := CopyStr(BankTimeZone, 1, MaxStrLen(PontoAccount."Bank Time Zone"));
            end;

        if PontoAccount."Bank Account No." = '' then
            PontoAccount."Bank Account No." := FindBankAccountByIban(PontoAccount.IBAN);

        if IsNew then
            PontoAccount.Insert()
        else
            PontoAccount.Modify();
    end;

    local procedure InsertTransaction(PontoAccount: Record "Ponto Account"; Item: JsonObject; TxDate: Date; var BankAccRec: Record "Bank Acc. Reconciliation"): Boolean
    var
        PontoTransaction: Record "Ponto Transaction";
        RecLine: Record "Bank Acc. Reconciliation Line";
        Attributes: JsonObject;
        TransactionId: Text;
        Remittance: Text;
        Counterpart: Text;
    begin
        TransactionId := GetText(Item, 'id');
        if (TransactionId = '') or PontoTransaction.Get(TransactionId) then
            exit(false);
        Attributes := GetObject(Item, 'attributes');

        GetOpenStatement(PontoAccount."Bank Account No.", BankAccRec);

        Remittance := GetText(Attributes, 'remittanceInformation');
        Counterpart := GetText(Attributes, 'counterpartName');

        RecLine.Init();
        RecLine."Statement Type" := BankAccRec."Statement Type";
        RecLine."Bank Account No." := BankAccRec."Bank Account No.";
        RecLine."Statement No." := BankAccRec."Statement No.";
        RecLine."Statement Line No." := NextLineNo(BankAccRec);
        RecLine."Transaction Date" := TxDate;
        RecLine."Value Date" := GetDate(Attributes, 'valueDate', WindowsTimeZone(PontoAccount."Bank Time Zone"));
        RecLine.Description := CopyStr(BuildDescription(Counterpart, Remittance, GetText(Attributes, 'description')), 1, MaxStrLen(RecLine.Description));
        RecLine."Related-Party Name" := CopyStr(Counterpart, 1, MaxStrLen(RecLine."Related-Party Name"));
        RecLine."Related-Party Bank Acc. No." := CopyStr(GetText(Attributes, 'counterpartReference'), 1, MaxStrLen(RecLine."Related-Party Bank Acc. No."));
        RecLine."Transaction Text" := CopyStr(Remittance, 1, MaxStrLen(RecLine."Transaction Text"));
        RecLine."Additional Transaction Info" := CopyStr(GetText(Attributes, 'additionalInformation'), 1, MaxStrLen(RecLine."Additional Transaction Info"));
        RecLine."Transaction ID" := CopyStr(TransactionId, 1, MaxStrLen(RecLine."Transaction ID"));
        if GetText(Attributes, 'remittanceInformationType') = 'structured' then
            RecLine."Payment Reference No." := CopyStr(DelChr(Remittance, '=', ' '), 1, MaxStrLen(RecLine."Payment Reference No."));
        RecLine.Validate("Statement Amount", GetDecimal(Attributes, 'amount'));
        RecLine.Insert(true);

        if TxDate > BankAccRec."Statement Date" then begin
            BankAccRec."Statement Date" := TxDate;
            BankAccRec.Modify();
        end;

        PontoTransaction.Init();
        PontoTransaction."Ponto Transaction Id" := CopyStr(TransactionId, 1, MaxStrLen(PontoTransaction."Ponto Transaction Id"));
        PontoTransaction."Ponto Account Id" := PontoAccount."Ponto Account Id";
        PontoTransaction."Execution Date" := TxDate;
        PontoTransaction."Value Date" := RecLine."Value Date";
        PontoTransaction.Amount := RecLine."Statement Amount";
        PontoTransaction."Currency Code" := CopyStr(GetText(Attributes, 'currency'), 1, MaxStrLen(PontoTransaction."Currency Code"));
        PontoTransaction."Counterpart Name" := CopyStr(Counterpart, 1, MaxStrLen(PontoTransaction."Counterpart Name"));
        PontoTransaction."Counterpart IBAN" := CopyStr(GetText(Attributes, 'counterpartReference'), 1, MaxStrLen(PontoTransaction."Counterpart IBAN"));
        PontoTransaction."Remittance Information" := CopyStr(Remittance, 1, MaxStrLen(PontoTransaction."Remittance Information"));
        PontoTransaction."Remittance Type" := CopyStr(GetText(Attributes, 'remittanceInformationType'), 1, MaxStrLen(PontoTransaction."Remittance Type"));
        PontoTransaction.Description := CopyStr(GetText(Attributes, 'description'), 1, MaxStrLen(PontoTransaction.Description));
        PontoTransaction."End-to-End Id" := CopyStr(GetText(Attributes, 'endToEndId'), 1, MaxStrLen(PontoTransaction."End-to-End Id"));
        PontoTransaction."Bank Account No." := RecLine."Bank Account No.";
        PontoTransaction."Statement No." := RecLine."Statement No.";
        PontoTransaction."Statement Line No." := RecLine."Statement Line No.";
        PontoTransaction."Imported At" := CurrentDateTime();
        PontoTransaction.Insert();
        exit(true);
    end;

    local procedure GetOpenStatement(BankAccountNo: Code[20]; var BankAccRec: Record "Bank Acc. Reconciliation")
    begin
        if (BankAccRec."Bank Account No." = BankAccountNo) and (BankAccRec."Statement No." <> '') then
            exit;
        // Gebruik het open betalingsreconciliatiedagboek van deze bankrekening; anders een nieuw.
        BankAccRec.Reset();
        BankAccRec.SetRange("Statement Type", BankAccRec."Statement Type"::"Payment Application");
        BankAccRec.SetRange("Bank Account No.", BankAccountNo);
        if BankAccRec.FindLast() then
            exit;
        Clear(BankAccRec);
        BankAccRec.CreateNewBankPaymentAppBatch(BankAccountNo, BankAccRec);
        BankAccRec.Get(BankAccRec."Statement Type"::"Payment Application", BankAccountNo, BankAccRec."Statement No.");
    end;

    local procedure NextLineNo(BankAccRec: Record "Bank Acc. Reconciliation"): Integer
    var
        RecLine: Record "Bank Acc. Reconciliation Line";
    begin
        RecLine.SetRange("Statement Type", BankAccRec."Statement Type");
        RecLine.SetRange("Bank Account No.", BankAccRec."Bank Account No.");
        RecLine.SetRange("Statement No.", BankAccRec."Statement No.");
        if RecLine.FindLast() then
            exit(RecLine."Statement Line No." + 10000);
        exit(10000);
    end;

    local procedure BuildDescription(Counterpart: Text; Remittance: Text; BankDescription: Text): Text
    begin
        if (Counterpart <> '') and (Remittance <> '') then
            exit(Counterpart + ' - ' + Remittance);
        if Counterpart <> '' then
            exit(Counterpart);
        if Remittance <> '' then
            exit(Remittance);
        exit(BankDescription);
    end;

    local procedure FindBankAccountByIban(Iban: Text): Code[20]
    var
        BankAccount: Record "Bank Account";
        Wanted: Text;
    begin
        Wanted := NormalizeIban(Iban);
        if Wanted = '' then
            exit('');
        if BankAccount.FindSet() then
            repeat
                if (NormalizeIban(BankAccount.IBAN) = Wanted) or (NormalizeIban(BankAccount."Bank Account No.") = Wanted) then
                    exit(BankAccount."No.");
            until BankAccount.Next() = 0;
        exit('');
    end;

    [TryFunction]
    local procedure TryGetBankTimeZone(InstitutionId: Text; var BankTimeZone: Text)
    var
        Response: JsonObject;
    begin
        Response := PontoApi.GetJson('/financial-institutions/' + InstitutionId);
        BankTimeZone := GetText(GetObject(GetObject(Response, 'data'), 'attributes'), 'timeZone');
    end;

    /// <summary>Zet een IANA-tijdzone van Ponto (Europe/Helsinki) om naar de Windows-naam die Business Central kent.</summary>
    local procedure WindowsTimeZone(IanaName: Text): Text
    begin
        case IanaName of
            'Europe/London', 'Europe/Dublin', 'Europe/Lisbon', 'Atlantic/Canary', 'Atlantic/Madeira':
                exit('GMT Standard Time');
            'Europe/Brussels', 'Europe/Paris', 'Europe/Madrid', 'Europe/Copenhagen':
                exit('Romance Standard Time');
            'Europe/Prague', 'Europe/Bratislava', 'Europe/Budapest', 'Europe/Ljubljana', 'Europe/Belgrade':
                exit('Central Europe Standard Time');
            'Europe/Warsaw', 'Europe/Zagreb', 'Europe/Sarajevo', 'Europe/Skopje':
                exit('Central European Standard Time');
            'Europe/Helsinki', 'Europe/Tallinn', 'Europe/Riga', 'Europe/Vilnius', 'Europe/Sofia', 'Europe/Kiev', 'Europe/Kyiv':
                exit('FLE Standard Time');
            'Europe/Bucharest', 'Europe/Athens', 'Asia/Nicosia':
                exit('GTB Standard Time');
            'Pacific/Noumea':
                exit('Central Pacific Standard Time');
            'Indian/Reunion':
                exit('Mauritius Standard Time');
        end;
        // Amsterdam, Berlijn, Rome, Wenen, Stockholm, Oslo, Luxemburg, CET en onbekend: Midden-Europese tijd.
        exit(DefaultTimeZoneTok);
    end;

    local procedure NormalizeIban(Value: Text): Text
    begin
        exit(UpperCase(DelChr(Value, '=', ' .-')));
    end;

    local procedure GetNextLink(Response: JsonObject): Text
    var
        Links: JsonToken;
        Next: JsonToken;
    begin
        if not Response.Get('links', Links) then
            exit('');
        if not Links.IsObject() then
            exit('');
        if not Links.AsObject().Get('next', Next) then
            exit('');
        if Next.AsValue().IsNull() then
            exit('');
        exit(Next.AsValue().AsText());
    end;

    local procedure GetLatestSynchronization(Item: JsonObject): DateTime
    var
        Meta: JsonObject;
        Sync: JsonObject;
    begin
        Meta := GetObject(Item, 'meta');
        Sync := GetObject(Meta, 'latestSynchronization');
        if Sync.Contains('attributes') then
            Sync := GetObject(Sync, 'attributes');
        exit(GetDateTime(Sync, 'updatedAt'));
    end;

    local procedure GetObject(Json: JsonObject; Name: Text) Result: JsonObject
    var
        Token: JsonToken;
    begin
        if Json.Get(Name, Token) then
            if Token.IsObject() then
                Result := Token.AsObject();
    end;

    local procedure GetText(Json: JsonObject; Name: Text): Text
    var
        Token: JsonToken;
    begin
        if not Json.Get(Name, Token) then
            exit('');
        if not Token.IsValue() then
            exit('');
        if Token.AsValue().IsNull() then
            exit('');
        exit(Token.AsValue().AsText());
    end;

    local procedure GetDecimal(Json: JsonObject; Name: Text): Decimal
    var
        Token: JsonToken;
    begin
        if not Json.Get(Name, Token) then
            exit(0);
        if not Token.IsValue() then
            exit(0);
        if Token.AsValue().IsNull() then
            exit(0);
        exit(Token.AsValue().AsDecimal());
    end;

    local procedure GetDate(Json: JsonObject; Name: Text; TimeZoneId: Text) Result: Date
    var
        TimeZone: Codeunit "Time Zone";
        Value: Text;
        UtcDateTime: DateTime;
        Hours: Integer;
        Minutes: Integer;
        MsOfDay: BigInteger;
    begin
        // Ponto geeft middernacht bij de bank in UTC, bijvoorbeeld 2026-08-25T22:00:00.000Z voor 26 augustus in
        // Nederland. Reken om naar de tijdzone van de bank (met zomertijd) en neem dan de datum.
        Value := GetText(Json, Name);
        if StrLen(Value) < 10 then
            exit(0D);
        if not Evaluate(Result, CopyStr(Value, 1, 10), 9) then
            exit(0D);
        if StrLen(Value) < 16 then
            exit(Result);
        if not Evaluate(Hours, CopyStr(Value, 12, 2)) then
            exit(Result);
        if not Evaluate(Minutes, CopyStr(Value, 15, 2)) then
            exit(Result);
        UtcDateTime := CreateDateTime(Result, 000000T);
        if not Evaluate(UtcDateTime, Value, 9) then
            exit(Result);
        MsOfDay := (Hours * 60 + Minutes) * 60000;
        MsOfDay += TimeZone.GetTimezoneOffset(UtcDateTime, TimeZoneId);
        if MsOfDay >= 86400000 then
            Result := Result + 1
        else
            if MsOfDay < 0 then
                Result := Result - 1;
    end;

    local procedure GetDateTime(Json: JsonObject; Name: Text) Result: DateTime
    var
        Value: Text;
    begin
        Value := GetText(Json, Name);
        if Value = '' then
            exit(0DT);
        if not Evaluate(Result, Value, 9) then
            exit(0DT);
    end;
}
