codeunit 50400 "Ponto API"
{
    // Praat rechtstreeks met de Ponto API (api.myponto.com).
    // Inloggen met OAuth2 client credentials: geen clientcertificaat, geen request signing.
    // Het toegangstoken blijft alleen in het geheugen van deze sessie.
    SingleInstance = true;

    var
        [NonDebuggable]
        AccessToken: SecretText;
        TokenExpiresAt: DateTime;
        TokenClientId: Text;
        MissingSetupErr: Label 'First fill in the client ID and the client secret on the Ponto Setup page.';
        HttpErr: Label 'Ponto returned an error (%1) for %2: %3', Comment = '%1 = HTTP status, %2 = address, %3 = error message';
        NoConnectionErr: Label 'Ponto cannot be reached (%1). Is "Allow HttpClient Requests" turned on for this extension in Extension Management?', Comment = '%1 = address';

    procedure TestConnection()
    begin
        Clear(AccessToken);
        TokenExpiresAt := 0DT;
        EnsureToken();
    end;

    procedure BaseUrl(): Text
    var
        PontoSetup: Record "Ponto Setup";
    begin
        PontoSetup.GetRecordOnce();
        if PontoSetup."API Base URL" = '' then
            exit('https://api.myponto.com');
        exit(PontoSetup."API Base URL".TrimEnd('/'));
    end;

    /// <summary>Doet een GET op een pad (begint met /) of een volledig adres van Ponto en geeft het JSON-antwoord terug.</summary>
    [NonDebuggable]
    procedure GetJson(PathOrUrl: Text) Result: JsonObject
    var
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        Url: Text;
        Body: Text;
    begin
        EnsureToken();
        Url := ToUrl(PathOrUrl);
        Request.Method := 'GET';
        Request.SetRequestUri(Url);
        Request.GetHeaders(Headers);
        Headers.Add('Accept', 'application/json');
        Headers.Add('Authorization', SecretStrSubstNo('Bearer %1', AccessToken));
        if not Client.Send(Request, Response) then
            Error(NoConnectionErr, Url);
        Response.Content.ReadAs(Body);
        if not Response.IsSuccessStatusCode() then
            Error(HttpErr, Response.HttpStatusCode(), Url, ErrorDetail(Body));
        Result.ReadFrom(Body);
    end;

    [NonDebuggable]
    local procedure EnsureToken()
    var
        PontoSetup: Record "Ponto Setup";
        Base64Convert: Codeunit "Base64 Convert";
        Client: HttpClient;
        Request: HttpRequestMessage;
        Response: HttpResponseMessage;
        Headers: HttpHeaders;
        ContentHeaders: HttpHeaders;
        Content: HttpContent;
        Body: Text;
        Url: Text;
        TokenJson: JsonObject;
        Token: JsonToken;
        ExpiresIn: Integer;
        ClientSecret: SecretText;
    begin
        PontoSetup.GetRecordOnce();
        if (not AccessToken.IsEmpty()) and (TokenClientId = PontoSetup."Client ID") and (CurrentDateTime() < TokenExpiresAt) then
            exit;

        ClientSecret := PontoSetup.GetClientSecret();
        if (PontoSetup."Client ID" = '') or ClientSecret.IsEmpty() then
            Error(MissingSetupErr);

        Url := BaseUrl() + '/oauth2/token';
        Content.WriteFrom('grant_type=client_credentials');
        Content.GetHeaders(ContentHeaders);
        if ContentHeaders.Contains('Content-Type') then
            ContentHeaders.Remove('Content-Type');
        ContentHeaders.Add('Content-Type', 'application/x-www-form-urlencoded');

        Request.Method := 'POST';
        Request.SetRequestUri(Url);
        Request.Content := Content;
        Request.GetHeaders(Headers);
        Headers.Add('Accept', 'application/json');
        Headers.Add('Authorization', SecretStrSubstNo('Basic %1', Base64Convert.ToBase64(SecretStrSubstNo('%1:%2', PontoSetup."Client ID", ClientSecret))));

        if not Client.Send(Request, Response) then
            Error(NoConnectionErr, Url);
        Response.Content.ReadAs(Body);
        if not Response.IsSuccessStatusCode() then
            Error(HttpErr, Response.HttpStatusCode(), Url, ErrorDetail(Body));

        TokenJson.ReadFrom(Body);
        TokenJson.Get('access_token', Token);
        AccessToken := Token.AsValue().AsText();
        ExpiresIn := 1800;
        if TokenJson.Get('expires_in', Token) then
            ExpiresIn := Token.AsValue().AsInteger();
        // Een minuut marge, zodat een token niet halverwege een reeks aanroepen verloopt.
        TokenExpiresAt := CurrentDateTime() + (ExpiresIn - 60) * 1000;
        TokenClientId := PontoSetup."Client ID";
    end;

    local procedure ToUrl(PathOrUrl: Text): Text
    begin
        if PathOrUrl.StartsWith('https://') then
            exit(PathOrUrl);
        exit(BaseUrl() + PathOrUrl);
    end;

    local procedure ErrorDetail(Body: Text): Text
    var
        Json: JsonObject;
        Errors: JsonToken;
        FirstError: JsonToken;
        Detail: JsonToken;
    begin
        // Ponto geeft fouten als {"errors":[{"code":..,"detail":..}]}; toon alleen code en detail.
        if not Json.ReadFrom(Body) then
            exit(CopyStr(Body, 1, 250));
        if not Json.Get('errors', Errors) then
            exit(CopyStr(Body, 1, 250));
        if not Errors.IsArray() then
            exit(CopyStr(Body, 1, 250));
        if not Errors.AsArray().Get(0, FirstError) then
            exit(CopyStr(Body, 1, 250));
        if FirstError.AsObject().Get('detail', Detail) then
            exit(Detail.AsValue().AsText());
        exit(CopyStr(Body, 1, 250));
    end;
}
