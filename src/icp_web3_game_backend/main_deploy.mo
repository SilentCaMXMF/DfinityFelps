import Debug "mo:base/Debug";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";

actor DfinyFelps {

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

    public type Player = {
        principal: Principal;
        pets: [Nat];
        felBalance: Nat;
        icpBalance: Nat;
    };

    // Storage
    private stable var nextPetId: Nat = 1;
    private stable var nextPlayerId: Nat = 1;
    private stable var gameTreasury: Nat = 100000000000; // 1000 ICP initial treasury
    private stable var petEntries: [(Nat, Pet)] = [];
    private stable var playerEntries: [(Principal, Player)] = [];

    // Simple arrays for storage (avoiding HashMap complexity)
    private var pets: [Pet] = [];
    private var players: [Player] = [];

    // Initialize from stable storage
    system func postupgrade() {
        pets := Array.map<(Nat, Pet), Pet>(petEntries, func((_, pet)) = pet);
        players := Array.map<(Principal, Player), Player>(playerEntries, func((_, player)) = player);
        petEntries := [];
        playerEntries := [];
    };

    system func preupgrade() {
        petEntries := Array.mapEntries<Pet>(pets, func(pet, i) = (pet.id, pet));
        playerEntries := Array.mapEntries<Player>(players, func(player, i) = (player.principal, player));
    };

    // Helper functions
    private func findPlayer(principal: Principal) : ?Player {
        Array.find<Player>(players, func(p) = p.principal == principal)
    };

    private func findPet(petId: Nat) : ?Pet {
        Array.find<Pet>(pets, func(p) = p.id == petId)
    };

    private func updatePlayer(updatedPlayer: Player) {
        players := Array.map<Player, Player>(players, func(p) {
            if (p.principal == updatedPlayer.principal) updatedPlayer else p
        });
    };

    private func addPlayer(newPlayer: Player) {
        players := Array.append<Player>(players, [newPlayer]);
    };

    private func addPet(newPet: Pet) {
        pets := Array.append<Pet>(pets, [newPet]);
    };

    // Public functions
    public func initializePlayer() : async Result.Result<Player, Text> {
        let caller = msg.caller;
        
        switch (findPlayer(caller)) {
            case (?existingPlayer) {
                #ok(existingPlayer)
            };
            case null {
                let newPlayer: Player = {
                    principal = caller;
                    pets = [];
                    felBalance = 100; // Starter FEL tokens
                    icpBalance = 50000000; // 0.5 ICP starter balance
                };
                addPlayer(newPlayer);
                #ok(newPlayer)
            };
        }
    };

    public func adoptPet(name: Text, petType: PetType) : async Result.Result<Pet, Text> {
        let caller = msg.caller;
        
        switch (findPlayer(caller)) {
            case null { 
                #err("Player not found. Please initialize your account first.") 
            };
            case (?player) {
                if (player.icpBalance < 10000000) { // 0.1 ICP adoption cost
                    return #err("Insufficient ICP balance to adopt a pet.");
                };

                let newPet: Pet = {
                    id = nextPetId;
                    name = name;
                    petType = petType;
                    level = 1;
                    health = 100;
                    attack = 20;
                    defense = 15;
                    owner = caller;
                };

                addPet(newPet);
                nextPetId += 1;

                let updatedPlayer: Player = {
                    player with
                    pets = Array.append<Nat>(player.pets, [newPet.id]);
                    icpBalance = player.icpBalance - 10000000;
                };
                updatePlayer(updatedPlayer);

                #ok(newPet)
            };
        }
    };

    // Query functions
    public query func getPlayer() : async ?Player {
        findPlayer(msg.caller)
    };

    public query func getPlayerPets() : async [Pet] {
        switch (findPlayer(msg.caller)) {
            case (?player) {
                Array.mapFilter<Nat, Pet>(player.pets, func(petId: Nat) {
                    findPet(petId)
                })
            };
            case null { [] };
        }
    };

    public query func getTreasuryBalance() : async Nat {
        gameTreasury
    };

    public query func getGameStats() : async {playersCount: Nat; petsCount: Nat; treasuryBalance: Nat} {
        {
            playersCount = players.size();
            petsCount = pets.size();
            treasuryBalance = gameTreasury;
        }
    };
}