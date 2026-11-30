actor class Signer(owner : Principal) {
  type KeyId = { curve : { #secp256k1 }; name : Text };
  transient let ic = actor "aaaaa-aa" : actor {
    ecdsa_public_key : { canister_id : ?Principal; derivation_path : [Blob]; key_id : KeyId }
      -> async { public_key : Blob; chain_code : Blob };
    sign_with_ecdsa : { message_hash : Blob; derivation_path : [Blob]; key_id : KeyId }
      -> async { signature : Blob };
  };
  transient let key = { curve = #secp256k1; name = "key_1" };

  // This canister's own public key: its Bitcoin address is derived from a hash of it.
  public func publicKey() : async Blob {
    (await ic.ecdsa_public_key({ canister_id = null; derivation_path = []; key_id = key })).public_key
  };

  // A 34-machine subnet signs as a group. No machine ever holds the whole private key.
  public shared ({ caller }) func sign(txHash : Blob) : async Blob {
    assert caller == owner;   // without this, anyone could have it sign anything
    (await (with cycles = 30_000_000_000) ic.sign_with_ecdsa({
      message_hash = txHash; derivation_path = []; key_id = key })).signature
  };
};
