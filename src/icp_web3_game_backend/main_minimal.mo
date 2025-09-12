import Debug "mo:base/Debug";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";

persistent actor DfinyFelps {

    // Types
    public type PetType = {
        #Fire;
        #Water;
        #Earth;
        #Air;
    };

    public type Pet = {
        id: Nat;
        name: Text;
        petType: PetType;
        level: Nat;
        health: Nat;
        attack: Nat;
        defense: Nat;
        owner: Principal;
    };

    // Simple storage
    private stable var gameTreasury: Nat = 100000000000; // 1000 ICP treasury
    private stable var totalPets: Nat = 0;
    private stable var totalPlayers: Nat = 0;

    // Public functions
    public func createPet(name: Text, petType: PetType) : async Result.Result<Pet, Text> {
        totalPets += 1;
        
        let newPet: Pet = {
            id = totalPets;
            name = name;
            petType = petType;
            level = 1;
            health = 100;
            attack = 20;
            defense = 15;
            owner = Principal.fromText("2vxsx-fae"); // Placeholder owner
        };

        #ok(newPet)
    };

    public func joinGame() : async Result.Result<Text, Text> {
        totalPlayers += 1;
        #ok("Welcome to DfinyFelps! You are player #" # Nat.toText(totalPlayers))
    };

    // Query functions
    public query func getGameStats() : async {totalPets: Nat; totalPlayers: Nat; treasuryBalance: Nat} {
        {
            totalPets = totalPets;
            totalPlayers = totalPlayers;
            treasuryBalance = gameTreasury;
        }
    };

    public query func greet(name : Text) : async Text {
        "Hello, " # name # "! Welcome to DfinyFelps, the premier Web3 pet game on ICP!"
    };
}