import Text "mo:core/Text";

actor Site {
  type Request = { method : Text; url : Text; headers : [(Text, Text)]; body : Blob };
  type Response = { status_code : Nat16; headers : [(Text, Text)]; body : Blob };

  public query func http_request(_ : Request) : async Response {
    { status_code = 200;
      headers = [("content-type", "text/html")];
      body = Text.encodeUtf8("<h1>Served by a canister</h1>") }
  };
};
