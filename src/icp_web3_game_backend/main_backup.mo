import Debug "mo:base/Debug";
import HashMap "mo:base/HashMap";
import Principal "mo:base/Principal";
import Result "mo:base/Result";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import Int "mo:base/Int";
import Nat "mo:base/Nat";
import Text "mo:base/Text";
import Float "mo:base/Float";

actor {
    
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
        experience: Nat;
        health: Nat;
        maxHealth: Nat;
        attack: Nat;
        defense: Nat;
        owner: Principal;
        lastFed: Int;
    };
    
    public type Item = {
        id: Nat;
        name: Text;
        itemType: Text;
        rarity: Text;
        effect: Nat;
    };
    
    public type Player = {
        principal: Principal;
        pets: [Nat];
        items: [Nat];
        icpBalance: Nat; // Balance in e8s (smallest ICP unit)
        level: Nat;
        experience: Nat;
        createdAt: Int;
        lastActive: Int;
    };
    
    public type BattleResult = {
        winner: Principal;
        loser: Principal;
        experienceGained: Nat;
        coinsWon: Nat;
    };

    // Storage
    private stable var nextPetId: Nat = 1;
    private stable var nextItemId: Nat = 1;
    private stable var petEntries: [(Nat, Pet)] = [];
    private stable var playerEntries: [(Principal, Player)] = [];
    private stable var itemEntries: [(Nat, Item)] = [];
    
    private var pets = HashMap.fromIter<Nat, Pet>(petEntries.vals(), 10, Nat.equal, Nat.hash);
    private var players = HashMap.fromIter<Principal, Player>(playerEntries.vals(), 10, Principal.equal, Principal.hash);
    private var items = HashMap.fromIter<Nat, Item>(itemEntries.vals(), 10, Nat.equal, Nat.hash);
    
    // Constants (prices in ICP e8s - 1 ICP = 100,000,000 e8s)
    private let ADOPTION_COST: Nat = 10000000; // 0.1 ICP
    private let FEED_COST: Nat = 1000000; // 0.01 ICP
    private let BATTLE_REWARD: Nat = 5000000; // 0.05 ICP
    private let STARTER_BALANCE: Nat = 50000000; // 0.5 ICP starting balance
    private let FEED_INTERVAL: Int = 24 * 60 * 60 * 1000000000; // 24 hours in nanoseconds
    
    // Treasury system
    private let TREASURY_COMMISSION_PERCENT: Float = 0.2; // 0.2% commission
    private stable var gameTreasury: Nat = 0; // Treasury balance in e8s
    private stable var gameOwner: Principal = Principal.fromText("2vxsx-fae"); // Replace with actual owner principal
    
    // System functions
    system func preupgrade() {
        petEntries := Iter.toArray(pets.entries());
        playerEntries := Iter.toArray(players.entries());
        itemEntries := Iter.toArray(items.entries());
    };
    
    system func postupgrade() {
        petEntries := [];
        playerEntries := [];
        itemEntries := [];
    };
    
    // Helper functions
    private func generateRandomStats(petType: PetType) : (Nat, Nat, Nat) {
        let seed = Int.abs(Time.now());
        let baseHealth = 80 + (seed % 40);
        let baseAttack = 15 + (seed % 20);
        let baseDefense = 10 + (seed % 15);
        
        switch (petType) {
            case (#Fire) { (baseHealth, baseAttack + 5, baseDefense) };
            case (#Water) { (baseHealth + 10, baseAttack, baseDefense + 3) };
            case (#Earth) { (baseHealth + 15, baseAttack, baseDefense + 5) };
            case (#Air) { (baseHealth, baseAttack + 8, baseDefense) };
        };
    };
    
    private func calculateTreasuryCommission(amount: Nat) : Nat {
        let amountFloat = Float.fromInt(amount);
        let commissionFloat = amountFloat * (TREASURY_COMMISSION_PERCENT / 100.0);
        Int.abs(Float.toInt(Float.nearest(commissionFloat)))
    };
    
    private func collectTreasuryCommission(amount: Nat) : Nat {
        let commission = calculateTreasuryCommission(amount);
        gameTreasury += commission;
        commission
    };
    
    // Public functions
    public func initializePlayer() : async Result.Result<Player, Text> {
        switch (players.get(msg.caller)) {
            case (?existingPlayer) {
                // Update last active time and return existing player
                let updatedPlayer = {
                    existingPlayer with
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                #ok(updatedPlayer)
            };
            case null {
                // Calculate commission on starter balance (signup fee)
                let commission = collectTreasuryCommission(STARTER_BALANCE);
                let netStarterBalance = STARTER_BALANCE - commission;
                
                let newPlayer: Player = {
                    principal = msg.caller;
                    pets = [];
                    items = [];
                    icpBalance = netStarterBalance; // Net balance after commission
                    level = 1;
                    experience = 0;
                    createdAt = Time.now();
                    lastActive = Time.now();
                };
                players.put(msg.caller, newPlayer);
                #ok(newPlayer)
            };
        };
    };
    
    public func adoptPet(name: Text, petType: PetType) : async Result.Result<Pet, Text> {
        switch (players.get(msg.caller)) {
            case null { #err("Player not found. Please initialize your account first.") };
            case (?player) {
                let commission = calculateTreasuryCommission(ADOPTION_COST);
                let totalCost = ADOPTION_COST + commission;
                
                if (player.icpBalance < totalCost) {
                    return #err("Insufficient ICP balance. Need " # Nat.toText(totalCost) # " e8s (≈" # Float.toText(Float.fromInt(totalCost) / 100000000.0) # " ICP) to adopt a pet.");
                };
                
                let (health, attack, defense) = generateRandomStats(petType);
                let newPet: Pet = {
                    id = nextPetId;
                    name = name;
                    petType = petType;
                    level = 1;
                    experience = 0;
                    health = health;
                    maxHealth = health;
                    attack = attack;
                    defense = defense;
                    owner = msg.caller;
                    lastFed = Time.now();
                };
                
                pets.put(nextPetId, newPet);
                nextPetId += 1;
                
                // Collect commission and update player
                let _ = collectTreasuryCommission(ADOPTION_COST);
                let updatedPets = Array.append(player.pets, [newPet.id]);
                let updatedPlayer = {
                    player with
                    pets = updatedPets;
                    icpBalance = player.icpBalance - totalCost;
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                
                #ok(newPet)
            };
        };
    };
    
    public func feedPet(petId: Nat) : async Result.Result<Text, Text> {
        switch (players.get(msg.caller), pets.get(petId)) {
            case (?player, ?pet) {
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                let commission = calculateTreasuryCommission(FEED_COST);
                let totalCost = FEED_COST + commission;
                
                if (player.icpBalance < totalCost) {
                    return #err("Insufficient ICP balance. Need " # Nat.toText(totalCost) # " e8s (≈" # Float.toText(Float.fromInt(totalCost) / 100000000.0) # " ICP) to feed your pet.");
                };
                
                let currentTime = Time.now();
                if (currentTime - pet.lastFed < FEED_INTERVAL) {
                    return #err("Pet doesn't need food yet");
                };
                
                // Update pet
                let updatedPet = {
                    pet with
                    lastFed = currentTime;
                    health = Nat.min(pet.maxHealth, pet.health + 20);
                };
                pets.put(petId, updatedPet);
                
                // Collect commission and update player ICP balance
                let _ = collectTreasuryCommission(FEED_COST);
                let updatedPlayer = {
                    player with
                    icpBalance = player.icpBalance - totalCost;
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                
                #ok("Pet fed successfully!")
            };
            case (_, _) { #err("Player or pet not found") };
        };
    };
    
    // Query functions
    public query func getPlayer() : async ?Player {
        players.get(msg.caller)
    };
    
    public query func getPet(petId: Nat) : async ?Pet {
        pets.get(petId)
    };
    
    public query func getPlayerPets() : async [Pet] {
        switch (players.get(msg.caller)) {
            case (?player) {
                Array.mapFilter<Nat, Pet>(player.pets, func(petId: Nat) {
                    pets.get(petId)
                })
            };
            case null { [] };
        }
    };
    
    public query func getAllPets() : async [Pet] {
        Iter.toArray(pets.vals())
    };
    
    public query func getGameStats() : async {playersCount: Nat; petsCount: Nat; itemsCount: Nat; treasuryBalance: Nat} {
        {
            playersCount = players.size();
            petsCount = pets.size();
            itemsCount = items.size();
            treasuryBalance = gameTreasury;
        }
    };
    
    // Treasury management functions (only owner can access)
    public query func getTreasuryBalance() : async Nat {
        if (msg.caller != gameOwner) {
            return 0; // Non-owners can't see balance
        };
        gameTreasury
    };
    
    public func withdrawFromTreasury(amount: Nat) : async Result.Result<Text, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only game owner can withdraw from treasury");
        };
        
        if (amount > gameTreasury) {
            return #err("Insufficient treasury balance");
        };
        
        gameTreasury -= amount;
        #ok("Withdrawn " # Nat.toText(amount) # " e8s from treasury. Remaining balance: " # Nat.toText(gameTreasury) # " e8s")
    };
    
    public query func getCommissionRate() : async Float {
        TREASURY_COMMISSION_PERCENT
    };
};