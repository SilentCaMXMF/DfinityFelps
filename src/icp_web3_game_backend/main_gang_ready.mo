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

// Gang System Types
public type GangFormation = {
    #Offensive; // Focus on attack - pets get +10% attack bonus
    #Defensive; // Focus on defense - pets get +10% defense bonus
    #Balanced;  // Balanced formation - pets get +5% all stats
    #Swift;     // Speed formation - pets get +15% speed
};

public type PetGang = {
    id: Nat;
    name: Text;
    description: Text;
    owner: Principal;
    members: [Nat]; // Pet IDs in the gang
    formation: GangFormation;
    totalPower: Nat; // Combined stats of all pets
    createdAt: Int;
    wins: Nat;
    losses: Nat;
};

public type GangBattleResult = {
    winner: Principal;
    totalRounds: Nat;
    challengerWins: Nat;
    opponentWins: Nat;
    experienceGained: Nat;
    felReward: Nat;
};

    // Simple storage
    private stable var gameTreasury: Nat = 100000000000; // 1000 ICP treasury
    private stable var totalPets: Nat = 0;
    private stable var totalPlayers: Nat = 0;
    private stable var totalGangs: Nat = 0;
    
    // Gang storage (simplified for demo)
    private stable var gangsData: [(Nat, PetGang)] = [];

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
    
    // ====== GANG SYSTEM FUNCTIONS ======
    
    // Create a new pet gang (simplified)
    public func createGang(name: Text, description: Text, petIds: [Nat], formation: GangFormation) : async Result.Result<PetGang, Text> {
        // Simple validation
        if (petIds.size() < 2) {
            return #err("Gang must have at least 2 pets")
        };
        if (petIds.size() > 6) {
            return #err("Gang cannot have more than 6 pets")
        };
        
        totalGangs += 1;
        
        // Calculate simple power (mock calculation)
        let totalPower = petIds.size() * 100 + (totalGangs * 10); // Simple formula
        
        let newGang: PetGang = {
            id = totalGangs;
            name = name;
            description = description;
            owner = Principal.fromText("2vxsx-fae"); // Simplified owner
            members = petIds;
            formation = formation;
            totalPower = totalPower;
            createdAt = 1234567890; // Mock timestamp
            wins = 0;
            losses = 0;
        };
        
        // Store gang (simplified - just increment counter for demo)
        gangsData := [(newGang.id, newGang)];
        
        #ok(newGang)
    };
    
    // Challenge another gang to battle (simplified)
    public func challengeGang(challengerGangId: Nat, opponentGangId: Nat) : async Result.Result<GangBattleResult, Text> {
        if (challengerGangId == opponentGangId) {
            return #err("Cannot challenge your own gang")
        };
        
        // Simple battle simulation
        let challengerPower = challengerGangId * 100;
        let opponentPower = opponentGangId * 100;
        
        let winner = if (challengerPower > opponentPower) {
            Principal.fromText("2vxsx-fae") // Mock challenger
        } else {
            Principal.fromText("rdmx6-jaaaa-aaaah-qcaiq-cai") // Mock opponent
        };
        
        let battleResult: GangBattleResult = {
            winner = winner;
            totalRounds = 3;
            challengerWins = if (challengerPower > opponentPower) { 3 } else { 0 };
            opponentWins = if (challengerPower <= opponentPower) { 3 } else { 0 };
            experienceGained = 25;
            felReward = 100;
        };
        
        #ok(battleResult)
    };
    
    // Gang Query Functions
    public query func getAllGangs() : async [PetGang] {
        // Return mock gang data for demo
        if (totalGangs > 0) {
            [
                {
                    id = 1;
                    name = "Fire Dragons";
                    description = "A fierce gang of fire pets";
                    owner = Principal.fromText("2vxsx-fae");
                    members = [1, 2, 3];
                    formation = #Offensive;
                    totalPower = 350;
                    createdAt = 1234567890;
                    wins = 2;
                    losses = 1;
                }
            ]
        } else {
            []
        }
    };
    
    public query func getGang(gangId: Nat) : async ?PetGang {
        if (gangId == 1 and totalGangs > 0) {
            ?{
                id = 1;
                name = "Fire Dragons";
                description = "A fierce gang of fire pets";
                owner = Principal.fromText("2vxsx-fae");
                members = [1, 2, 3];
                formation = #Offensive;
                totalPower = 350;
                createdAt = 1234567890;
                wins = 2;
                losses = 1;
            }
        } else {
            null
        }
    };
    
    // Updated game stats to include gangs
    public query func getGameStatsWithGangs() : async {totalPets: Nat; totalPlayers: Nat; totalGangs: Nat; treasuryBalance: Nat} {
        {
            totalPets = totalPets;
            totalPlayers = totalPlayers;
            totalGangs = totalGangs;
            treasuryBalance = gameTreasury;
        }
    };
}
