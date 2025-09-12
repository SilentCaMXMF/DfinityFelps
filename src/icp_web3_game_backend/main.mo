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
        lastBattle: Int;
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

    // Storage
    private stable var nextPetId: Nat = 1;
    private stable var nextItemId: Nat = 1;
    private stable var nextGangId: Nat = 1;
    private stable var petEntries: [(Nat, Pet)] = [];
    private stable var playerEntries: [(Principal, Player)] = [];
    private stable var itemEntries: [(Nat, Item)] = [];
    private stable var gangEntries: [(Nat, PetGang)] = [];
    
    private var pets = HashMap.fromIter<Nat, Pet>(petEntries.vals(), 10, Nat.equal, Nat.hash);
    private var players = HashMap.fromIter<Principal, Player>(playerEntries.vals(), 10, Principal.equal, Principal.hash);
    private var items = HashMap.fromIter<Nat, Item>(itemEntries.vals(), 10, Nat.equal, Nat.hash);
    private var gangs = HashMap.fromIter<Nat, PetGang>(gangEntries.vals(), 10, Nat.equal, Nat.hash);
    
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
        gangEntries := Iter.toArray(gangs.entries());
    };
    
    system func postupgrade() {
        petEntries := [];
        playerEntries := [];
        itemEntries := [];
        gangEntries := [];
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
    
    // ====== GANG SYSTEM FUNCTIONS ======
    
    // Create a new pet gang
    public func createGang(name: Text, description: Text, petIds: [Nat], formation: GangFormation) : async Result.Result<PetGang, Text> {
        switch (players.get(msg.caller)) {
            case (?player) {
                // Validate gang size (minimum 2, maximum 6 pets)
                if (petIds.size() < 2) {
                    return #err("Gang must have at least 2 pets")
                };
                if (petIds.size() > 6) {
                    return #err("Gang cannot have more than 6 pets")
                };
                
                // Verify all pets belong to the caller and are not already in a gang
                for (petId in petIds.vals()) {
                    switch (pets.get(petId)) {
                        case (?pet) {
                            if (pet.owner != msg.caller) {
                                return #err("Pet " # Nat.toText(petId) # " does not belong to you")
                            };
                            
                            // Check if pet is already in another gang
                            let existingGang = Array.find<PetGang>(Iter.toArray(gangs.vals()), func(gang) {
                                Array.find<Nat>(gang.members, func(id) = id == petId) != null
                            });
                            if (existingGang != null) {
                                return #err("Pet " # Nat.toText(petId) # " is already in another gang")
                            };
                        };
                        case null {
                            return #err("Pet " # Nat.toText(petId) # " not found")
                        };
                    }
                };
                
                // Calculate total gang power
                let totalPower = calculateGangPower(petIds, formation);
                
                let newGang: PetGang = {
                    id = nextGangId;
                    name = name;
                    description = description;
                    owner = msg.caller;
                    members = petIds;
                    formation = formation;
                    totalPower = totalPower;
                    createdAt = Time.now();
                    lastBattle = 0;
                    wins = 0;
                    losses = 0;
                };
                
                gangs.put(nextGangId, newGang);
                nextGangId += 1;
                
                #ok(newGang)
            };
            case null {
                #err("Player not found. Please join the game first.")
            };
        }
    };
    
    // Challenge another gang to battle
    public func challengeGang(challengerGangId: Nat, opponentGangId: Nat) : async Result.Result<GangBattleResult, Text> {
        switch (gangs.get(challengerGangId), gangs.get(opponentGangId)) {
            case (?challengerGang, ?opponentGang) {
                if (challengerGang.owner != msg.caller) {
                    return #err("You don't own the challenger gang")
                };
                
                if (challengerGang.id == opponentGang.id) {
                    return #err("Cannot challenge your own gang")
                };
                
                // Execute simplified gang battle
                let battleResult = executeSimpleGangBattle(challengerGang, opponentGang);
                
                // Update gang win/loss records
                updateGangStats(challengerGangId, opponentGangId, battleResult.winner);
                
                #ok(battleResult)
            };
            case (_, _) {
                #err("One or both gangs not found")
            };
        }
    };
    
    // Calculate total gang power with formation bonuses
    private func calculateGangPower(petIds: [Nat], formation: GangFormation) : Nat {
        var totalPower: Nat = 0;
        
        for (petId in petIds.vals()) {
            switch (pets.get(petId)) {
                case (?pet) {
                    let basePower = pet.attack + pet.defense + pet.maxHealth;
                    let bonusPower = switch (formation) {
                        case (#Offensive) { (basePower * 110) / 100 }; // +10% attack focus
                        case (#Defensive) { (basePower * 110) / 100 }; // +10% defense focus  
                        case (#Balanced) { (basePower * 105) / 100 };  // +5% all stats
                        case (#Swift) { (basePower * 115) / 100 };     // +15% speed bonus
                    };
                    totalPower += bonusPower;
                };
                case null {}; // Pet not found, skip
            }
        };
        
        totalPower
    };
    
    // Execute simplified gang battle
    private func executeSimpleGangBattle(challengerGang: PetGang, opponentGang: PetGang) : GangBattleResult {
        let challengerPower = challengerGang.totalPower;
        let opponentPower = opponentGang.totalPower;
        
        // Simple power-based battle with some randomness
        let seed = Int.abs(Time.now());
        let randomFactor = (seed % 20) + 90; // 90-110% random factor
        let adjustedChallengerPower = (challengerPower * randomFactor) / 100;
        
        let winner = if (adjustedChallengerPower > opponentPower) {
            challengerGang.owner
        } else {
            opponentGang.owner
        };
        
        let maxRounds = Nat.min(challengerGang.members.size(), opponentGang.members.size());
        let challengerWins = if (winner == challengerGang.owner) { maxRounds } else { 0 };
        let opponentWins = if (winner == opponentGang.owner) { maxRounds } else { 0 };
        
        {
            winner = winner;
            totalRounds = maxRounds;
            challengerWins = challengerWins;
            opponentWins = opponentWins;
            experienceGained = 25;
            felReward = 100;
        }
    };
    
    // Update gang statistics after battle
    private func updateGangStats(challengerGangId: Nat, opponentGangId: Nat, winner: Principal) {
        switch (gangs.get(challengerGangId), gangs.get(opponentGangId)) {
            case (?challengerGang, ?opponentGang) {
                if (winner == challengerGang.owner) {
                    // Challenger won
                    let updatedChallenger = {
                        challengerGang with
                        wins = challengerGang.wins + 1;
                        lastBattle = Time.now();
                    };
                    let updatedOpponent = {
                        opponentGang with
                        losses = opponentGang.losses + 1;
                        lastBattle = Time.now();
                    };
                    gangs.put(challengerGangId, updatedChallenger);
                    gangs.put(opponentGangId, updatedOpponent);
                } else {
                    // Opponent won
                    let updatedChallenger = {
                        challengerGang with
                        losses = challengerGang.losses + 1;
                        lastBattle = Time.now();
                    };
                    let updatedOpponent = {
                        opponentGang with
                        wins = opponentGang.wins + 1;
                        lastBattle = Time.now();
                    };
                    gangs.put(challengerGangId, updatedChallenger);
                    gangs.put(opponentGangId, updatedOpponent);
                }
            };
            case (_, _) {}; // Gangs not found
        }
    };
    
    // Gang Query Functions
    public query func getMyGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangs.entries());
        Array.mapFilter<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) {
            if (gang.owner == msg.caller) { ?gang } else { null }
        })
    };
    
    public query func getGang(gangId: Nat) : async ?PetGang {
        gangs.get(gangId)
    };
    
    public query func getAllGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangs.entries());
        Array.map<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) = gang)
    };
    
    public query func getTopGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangs.entries());
        let gangsArray = Array.map<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) = gang);
        
        // Sort by wins (descending), then by total power
        Array.sort<PetGang>(gangsArray, func(a, b) {
            if (a.wins != b.wins) {
                if (a.wins > b.wins) #less else #greater
            } else {
                if (a.totalPower > b.totalPower) #less else #greater
            }
        })
    };
};
