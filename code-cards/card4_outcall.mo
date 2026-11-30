import Text "mo:core/Text";

actor Fetcher {
  type Header = { name : Text; value : Text };
  type Result = { status : Nat; headers : [Header]; body : Blob };
  type TransformArgs = { response : Result; context : Blob };
  transient let ic = actor "aaaaa-aa" : actor {
    http_request : {
      url : Text; max_response_bytes : ?Nat64; method : { #get; #head; #post };
      headers : [Header]; body : ?Blob;
      transform : ?{ function : shared query TransformArgs -> async Result; context : Blob };
      is_replicated : ?Bool; pricing_version : ?Nat32;
    } -> async Result;
  };

  // Every machine fetches; drop the parts that differ so they can agree.
  public query func clean(args : TransformArgs) : async Result {
    { args.response with headers = [] }
  };

  public func price() : async ?Text {
    let r = await (with cycles = 100_000_000_000) ic.http_request({
      url = "https://api.example.com/price?minute=1764600000";  // a fixed minute: every machine gets the same answer
      method = #get; headers = []; body = null;
      max_response_bytes = ?2_000; transform = ?{ function = clean; context = "" };
      is_replicated = null; pricing_version = ?2 });
    r.body.decodeUtf8()
  };
};
