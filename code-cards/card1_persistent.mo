import Map "mo:core/Map";
import Nat "mo:core/Nat";

actor Notes {
  var count = 0;                          // kept across upgrades
  let notes = Map.empty<Nat, Text>();     // no database server

  public func add(note : Text) : async Nat {
    count += 1;
    notes.add(Nat.compare, count, note);
    count
  };
  public query func get(id : Nat) : async ?Text { notes.get(Nat.compare, id) };
};
