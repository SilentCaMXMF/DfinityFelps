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
import Option "mo:base/Option";

actor {
    
    // Types
    public type PetType = {
        #Fire;
        #Water;
        #Earth;
        #Air;
    };
    
    public type ResourceType = {
        #Food: FoodType;
        #Material: MaterialType;
        #Potion: PotionType;
        #Cosmetic: CosmeticType;
    };
    
    public type FoodType = {
        #BasicFood;     // 🍖 Basic nutrition
        #PremiumFood;   // 🥩 Premium nutrition
        #TreatFood;     // 🍯 Special treats
        #RareFood;      // 🦞 Rare delicacies
    };
    
    public type MaterialType = {
        #Wood;          // 🪵 Common crafting
        #Stone;         // 🪨 Building material
        #Crystal;       // 💎 Rare crafting
        #MagicOre;      // ⚡ Legendary material
    };
    
    public type PotionType = {
        #HealthPotion;  // ❤️ Restore health
        #EnergyPotion;  // ⚡ Restore energy
        #LuckPotion;    // 🍀 Increase luck
        #ExperiencePotion; // ✨ Boost XP
    };
    
    public type CosmeticType = {
        #PetSkin: Text;     // Pet appearance
        #Background: Text;  // Environment theme
        #Accessory: Text;   // Pet accessories
    };
    
    public type MysteryBoxTier = {
        #Common;        // 70% drop rate
        #Rare;          // 25% drop rate  
        #Legendary;     // 4.5% drop rate
        #Unique;        // 0.5% drop rate
    };
    
    public type BiomeType = {
        #Forest;        // 🌲 Basic exploration
        #Desert;        // 🏜️ Hot climate
        #Ocean;         // 🌊 Water exploration  
        #Mountains;     // ⛰️ High altitude
        #Cave;          // 🕳️ Underground
        #MysticLand;    // ✨ Magical realm (unlockable)
    };
    
    public type MinigameType = {
        #TreeShaking;   // Shake trees for fruit
        #RockMining;    // Mine rocks for materials
        #FishCatching;  // Catch fish in water
        #TreasureHunt;  // Find buried treasure
        #CrystalHarvest; // Harvest magical crystals
    };
    
    public type WearableSlot = {
        #Head;          // Hats
        #Body;          // Jackets/Shirts
        #Hands;         // Gloves
        #Feet;          // Shoes
        #Eyes;          // Glasses
    };
    
    public type ItemType = {
        #Hat: Nat;      // 1-5 variations
        #Jacket: Nat;   // 1-5 variations
        #Shirt: Nat;    // 1-5 variations
        #Gloves: Nat;   // 1-5 variations
        #Shoes: Nat;    // 1-5 variations
        #Glasses: Nat;  // 1-5 variations
    };
    
    public type ItemAppearance = {
        variation: Nat; // 1-5 style variation
        colorScheme: Nat; // 1-10 color schemes
        pattern: Nat;   // 1-8 pattern variations
        material: Nat;  // 1-6 material types
    };
    
    public type WearableItem = {
        id: Nat;
        name: Text;
        description: Text;
        slot: WearableSlot;
        itemType: ItemType;
        appearance: ItemAppearance;
        rarity: MysteryBoxTier;
        attackBonus: Nat;
        defenseBonus: Nat;
        healthBonus: Nat;
        energyBonus: Nat;
        owner: Principal;
        nftMetadata: ?NFTMetadata;
    };
    
    public type ItemNFTMetadata = {
        tokenId: Nat;
        name: Text;
        description: Text;
        image: Text;
        attributes: [(Text, Text)];
        rarity: Text;
        itemType: Text;
    };
    
    public type MarketplaceAsset = {
        #Pet: Pet;
        #WearableItem: WearableItem;
        #Resource: Resource;
    };
    
    public type MarketplaceListing = {
        id: Nat;
        seller: Principal;
        asset: MarketplaceAsset;
        price: Nat; // Price in e8s (ICP)
        listedAt: Int;
        isActive: Bool;
        category: AssetCategory;
    };
    
    public type AssetCategory = {
        #Pets;
        #Wearables;
        #Resources;
    };
    
    public type TradeOffer = {
        id: Nat;
        offerer: Principal;
        target: Principal;
        offeredAssets: [MarketplaceAsset];
        requestedAssets: [MarketplaceAsset];
        icpOffered: Nat;
        icpRequested: Nat;
        status: TradeStatus;
        createdAt: Int;
        expiresAt: Int;
    };
    
    public type TradeStatus = {
        #Pending;
        #Accepted;
        #Rejected;
        #Expired;
        #Cancelled;
    };
    
    public type PlayerStash = {
        owner: Principal;
        pets: [Pet];
        wearableItems: [WearableItem];
        resources: [Resource];
        icpBalance: Nat;
        felBalance: Nat; // FEL token balance
        felTokens: [Nat]; // Owned FEL token IDs
        lastSyncTime: Int;
        gameSessionActive: Bool;
    };
    
    public type SyncData = {
        petsUpdated: [Pet];
        newPets: [Pet];
        newWearables: [WearableItem];
        newResources: [Resource];
        icpBalanceChange: Int; // Can be negative
        experienceGained: Nat;
    };
    
    // FEL Token System Types
    public type FELToken = {
        id: Nat;
        owner: Principal;
        tokenType: FELTokenType;
        mintedAt: Int;
        mintedBy: Principal;
        metadata: TokenMetadata;
    };
    
    public type FELTokenType = {
        #Pet: Pet;
        #WearableItem: WearableItem;
        #Resource: Resource;
        #GameCurrency: Nat; // Amount of FEL currency
    };
    
    public type TokenMetadata = {
        name: Text;
        description: Text;
        image: Text;
        attributes: [(Text, Text)];
        collection: Text;
        rarity: Text;
    };
    
    public type MintRequest = {
        id: Nat;
        requester: Principal;
        tokenType: FELTokenType;
        requestedAt: Int;
        status: MintStatus;
        approvedBy: ?Principal;
        processedAt: ?Int;
    };
    
    public type MintStatus = {
        #Pending;
        #Approved;
        #Rejected;
        #Minted;
    };
    
    public type TreasuryStats = {
        totalFELMinted: Nat;
        totalPetsMinted: Nat;
        totalItemsMinted: Nat;
        totalResourcesMinted: Nat;
        treasuryBalance: Nat;
        totalCommissionsCollected: Nat;
    };
    
    public type FELPackage = {
        id: Nat;
        name: Text;
        description: Text;
        felAmount: Nat;
        bonusPercentage: Nat; // Extra FEL bonus (0-100%)
        icpPrice: Nat; // Price in e8s (ICP)
        isActive: Bool;
        packageType: FELPackageType;
        createdAt: Int;
    };
    
    public type FELPackageType = {
        #Starter;     // Small package for beginners
        #Standard;    // Regular package
        #Premium;     // Large package with bonus
        #Mega;        // Huge package with big bonus
        #Legendary;   // Ultra package with massive bonus
    };
    
    public type FELPurchase = {
        id: Nat;
        buyer: Principal;
        packageId: Nat;
        felReceived: Nat;
        icpPaid: Nat;
        purchasedAt: Int;
        transactionHash: ?Text;
    };
    
    // Gang System Types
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
    
    public type GangFormation = {
        #Offensive; // Focus on attack - pets get +10% attack bonus
        #Defensive; // Focus on defense - pets get +10% defense bonus
        #Balanced;  // Balanced formation - pets get +5% all stats
        #Swift;     // Speed formation - pets get +15% energy
    };
    
    public type GangBattle = {
        id: Nat;
        challenger: Principal;
        opponent: Principal;
        challengerGangId: Nat;
        opponentGangId: Nat;
        battleRounds: [GangBattleRound];
        status: GangBattleStatus;
        winner: ?Principal;
        createdAt: Int;
        completedAt: ?Int;
    };
    
    public type GangBattleRound = {
        roundNumber: Nat;
        challengerPetId: Nat;
        opponentPetId: Nat;
        challengerMove: BattleMove;
        opponentMove: BattleMove;
        challengerDamage: Int;
        opponentDamage: Int;
        winner: ?Nat; // Pet ID of winner
        description: Text;
    };
    
    public type GangBattleStatus = {
        #WaitingForOpponent;
        #InProgress;
        #Completed;
        #Cancelled;
    };
    
    public type GangBattleResult = {
        winner: Principal;
        totalRounds: Nat;
        challengerWins: Nat;
        opponentWins: Nat;
        experienceGained: [(Nat, Nat)]; // Pet ID, XP gained
        mysteryBoxesWon: [MysteryBoxTier];
        felReward: Nat;
    };
    
    public type PetEquipment = {
        head: ?Nat;      // Hat item ID
        body: ?Nat;      // Jacket/Shirt item ID  
        hands: ?Nat;     // Gloves item ID
        feet: ?Nat;      // Shoes item ID
        eyes: ?Nat;      // Glasses item ID
    };
    
    public type PetBodyPart = {
        #Head: Nat;     // 1-5 variations
        #Body: Nat;     // 1-5 variations
        #Arms: Nat;     // 1-5 variations
        #Feet: Nat;     // 1-5 variations
        #Hands: Nat;    // 1-5 variations
    };
    
    public type PetAppearance = {
        head: Nat;      // Head variation (1-5)
        body: Nat;      // Body variation (1-5)
        arms: Nat;      // Arms variation (1-5)
        feet: Nat;      // Feet variation (1-5)
        hands: Nat;     // Hands variation (1-5)
        colorScheme: Nat; // Color scheme (1-10)
    };
    
    public type NFTMetadata = {
        tokenId: Nat;
        name: Text;
        description: Text;
        image: Text;    // IPFS hash or data URL
        attributes: [(Text, Text)];
        rarity: Text;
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
        energy: Nat;
        maxEnergy: Nat;
        owner: Principal;
        lastFed: Int;
        lastExplored: Int;
        equipment: PetEquipment;
        appearance: PetAppearance;
        nftMetadata: ?NFTMetadata;
        explorationPoints: Nat;
    };
    
    
    public type Resource = {
        id: Nat;
        resourceType: ResourceType;
        rarity: MysteryBoxTier;
        quantity: Nat;
        description: Text;
        effectPower: Nat; // How effective the resource is
    };
    
    public type MysteryBox = {
        id: Nat;
        tier: MysteryBoxTier;
        owner: Principal;
        obtainedAt: Int;
        isOpened: Bool;
    };
    
    public type ExplorationArea = {
        id: Nat;
        biome: BiomeType;
        name: Text;
        description: Text;
        requiredLevel: Nat;
        isHidden: Bool;
        discoveredBy: [Principal];
        resourceNodes: [Nat]; // Resource node IDs in this area
        minigames: [MinigameType];
    };
    
    public type ResourceNode = {
        id: Nat;
        resourceType: ResourceType;
        biome: BiomeType;
        lastHarvested: Int;
        harvestCooldown: Int; // Seconds between harvests
        requiredMinigame: MinigameType;
        harvestCount: Nat;
    };
    
    public type MinigameResult = {
        success: Bool;
        resourcesFound: [Resource];
        experienceGained: Nat;
        mysteryBoxChance: Bool;
    };
    
    public type LootItem = {
        #Resource: Resource;
        #Pet: Pet;
        #ICP: Nat;
        #WearableItem: WearableItem;
    };
    
    public type MysteryBoxResult = {
        loot: [LootItem];
        icpReward: Nat;
        rareFind: Bool;
    };
    
    public type BattleMove = {
        #Attack;
        #Defend;
        #Special;
    };
    
    public type BattleRound = {
        playerMove: BattleMove;
        opponentMove: BattleMove;
        playerDamage: Int;
        opponentDamage: Int;
        roundResult: Text;
    };
    
    public type BattleResult = {
        winner: Principal;
        rounds: [BattleRound];
        playerFinalHealth: Nat;
        opponentFinalHealth: Nat;
        experienceGained: Nat;
        mysteryBoxesWon: [MysteryBoxTier];
        battleReward: Nat;
    };
    
    public type Battle = {
        id: Nat;
        challenger: Principal;
        opponent: Principal;
        challengerPetId: Nat;
        opponentPetId: Nat;
        status: BattleStatus;
        rounds: [BattleRound];
        currentRound: Nat;
        challengerHealth: Nat;
        opponentHealth: Nat;
        createdAt: Int;
        lastMoveAt: Int;
    };
    
    public type BattleStatus = {
        #WaitingForOpponent;
        #InProgress;
        #WaitingForChallengerMove;
        #WaitingForOpponentMove;
        #Completed;
        #Cancelled;
    };
    
    public type Player = {
        principal: Principal;
        pets: [Nat];
        resources: [Nat];
        mysteryBoxes: [Nat];
        wearableItems: [Nat];
        icpBalance: Nat;
        level: Nat;
        experience: Nat;
        explorationEnergy: Nat;
        maxExplorationEnergy: Nat;
        discoveredAreas: [Nat];
        createdAt: Int;
        lastActive: Int;
        lastEnergyRestore: Int;
    };

    // Storage
    private stable var nextPetId: Nat = 1;
    private stable var nextResourceId: Nat = 1;
    private stable var nextMysteryBoxId: Nat = 1;
    private stable var nextAreaId: Nat = 1;
    private stable var nextNodeId: Nat = 1;
    private stable var nextBattleId: Nat = 1;
    private stable var nextWearableId: Nat = 1;
    private stable var nextListingId: Nat = 1;
    private stable var nextTradeId: Nat = 1;
    private stable var nextFELTokenId: Nat = 1;
    private stable var nextMintRequestId: Nat = 1;
    private stable var nextPackageId: Nat = 1;
    private stable var nextPurchaseId: Nat = 1;
    private stable var nextGangId: Nat = 1;
    private stable var nextGangBattleId: Nat = 1;
    
    private stable var petEntries: [(Nat, Pet)] = [];
    private stable var playerEntries: [(Principal, Player)] = [];
    private stable var resourceEntries: [(Nat, Resource)] = [];
    private stable var mysteryBoxEntries: [(Nat, MysteryBox)] = [];
    private stable var explorationAreaEntries: [(Nat, ExplorationArea)] = [];
    private stable var resourceNodeEntries: [(Nat, ResourceNode)] = [];
    private stable var battleEntries: [(Nat, Battle)] = [];
    private stable var wearableItemEntries: [(Nat, WearableItem)] = [];
    private stable var marketplaceListings: [(Nat, MarketplaceListing)] = [];
    private stable var tradeOffers: [(Nat, TradeOffer)] = [];
    private stable var playerStashes: [(Principal, PlayerStash)] = [];
    private stable var felTokens: [(Nat, FELToken)] = [];
    private stable var mintRequests: [(Nat, MintRequest)] = [];
    private stable var felPackages: [(Nat, FELPackage)] = [];
    private stable var felPurchases: [(Nat, FELPurchase)] = [];
    private stable var petGangs: [(Nat, PetGang)] = [];
    private stable var gangBattles: [(Nat, GangBattle)] = [];
    
    private let pets = HashMap.fromIter<Nat, Pet>(petEntries.vals(), 10, Nat.equal, Nat.hash);
    private let players = HashMap.fromIter<Principal, Player>(playerEntries.vals(), 10, Principal.equal, Principal.hash);
    private let resources = HashMap.fromIter<Nat, Resource>(resourceEntries.vals(), 100, Nat.equal, Nat.hash);
    private let mysteryBoxes = HashMap.fromIter<Nat, MysteryBox>(mysteryBoxEntries.vals(), 50, Nat.equal, Nat.hash);
    private let explorationAreas = HashMap.fromIter<Nat, ExplorationArea>(explorationAreaEntries.vals(), 20, Nat.equal, Nat.hash);
    private let resourceNodes = HashMap.fromIter<Nat, ResourceNode>(resourceNodeEntries.vals(), 100, Nat.equal, Nat.hash);
    private let battles = HashMap.fromIter<Nat, Battle>(battleEntries.vals(), 50, Nat.equal, Nat.hash);
    private let wearableItems = HashMap.fromIter<Nat, WearableItem>(wearableItemEntries.vals(), 100, Nat.equal, Nat.hash);
    private let listings = HashMap.fromIter<Nat, MarketplaceListing>(marketplaceListings.vals(), 100, Nat.equal, Nat.hash);
    private let trades = HashMap.fromIter<Nat, TradeOffer>(tradeOffers.vals(), 50, Nat.equal, Nat.hash);
    private let stashes = HashMap.fromIter<Principal, PlayerStash>(playerStashes.vals(), 100, Principal.equal, Principal.hash);
    private let felTokensMap = HashMap.fromIter<Nat, FELToken>(felTokens.vals(), 1000, Nat.equal, Nat.hash);
    private let mintRequestsMap = HashMap.fromIter<Nat, MintRequest>(mintRequests.vals(), 100, Nat.equal, Nat.hash);
    private let felPackagesMap = HashMap.fromIter<Nat, FELPackage>(felPackages.vals(), 50, Nat.equal, Nat.hash);
    private let felPurchasesMap = HashMap.fromIter<Nat, FELPurchase>(felPurchases.vals(), 1000, Nat.equal, Nat.hash);
    private let gangsMap = HashMap.fromIter<Nat, PetGang>(petGangs.vals(), 100, Nat.equal, Nat.hash);
    private let gangBattlesMap = HashMap.fromIter<Nat, GangBattle>(gangBattles.vals(), 200, Nat.equal, Nat.hash);
    
    // Constants
    private let ADOPTION_COST: Nat = 10000000; // 0.1 ICP
    private let EXPLORATION_ENERGY_COST: Nat = 10;
    private let ENERGY_RESTORE_INTERVAL: Int = 6 * 60 * 60 * 1000000000; // 6 hours
    private let ENERGY_RESTORE_AMOUNT: Nat = 50;
    private let MAX_EXPLORATION_ENERGY: Nat = 100;
    private let BATTLE_TIMEOUT: Int = 15 * 60 * 1000000000; // 15 minutes
    private let MAX_BATTLE_ROUNDS: Nat = 10;
    
    // Treasury system for DfinyFelps
    private let TREASURY_COMMISSION_PERCENT: Float = 0.2;
    private stable var gameTreasury: Nat = 0;
    private stable var gameOwner: Principal = Principal.fromText("2vxsx-fae");
    
    // FEL Token Treasury Stats
    private stable var totalFELMinted: Nat = 0;
    private stable var totalPetsMinted: Nat = 0;
    private stable var totalItemsMinted: Nat = 0;
    private stable var totalResourcesMinted: Nat = 0;
    private stable var totalCommissionsCollected: Nat = 0;
    private stable var totalFELSold: Nat = 0;
    private stable var totalICPFromFELSales: Nat = 0;
    
    // Production Phase Initial Treasury Deposit (imaginary for now)
    private let INITIAL_TREASURY_DEPOSIT: Nat = 100000000000; // 1000 ICP equivalent for production
    private stable var treasuryInitialized: Bool = false;
    
    // System functions
    system func preupgrade() {
        petEntries := Iter.toArray(pets.entries());
        playerEntries := Iter.toArray(players.entries());
        resourceEntries := Iter.toArray(resources.entries());
        mysteryBoxEntries := Iter.toArray(mysteryBoxes.entries());
        explorationAreaEntries := Iter.toArray(explorationAreas.entries());
        resourceNodeEntries := Iter.toArray(resourceNodes.entries());
        battleEntries := Iter.toArray(battles.entries());
        wearableItemEntries := Iter.toArray(wearableItems.entries());
        marketplaceListings := Iter.toArray(listings.entries());
        tradeOffers := Iter.toArray(trades.entries());
        playerStashes := Iter.toArray(stashes.entries());
        felTokens := Iter.toArray(felTokensMap.entries());
        mintRequests := Iter.toArray(mintRequestsMap.entries());
        felPackages := Iter.toArray(felPackagesMap.entries());
        felPurchases := Iter.toArray(felPurchasesMap.entries());
        petGangs := Iter.toArray(gangsMap.entries());
        gangBattles := Iter.toArray(gangBattlesMap.entries());
    };
    
    system func postupgrade() {
        petEntries := [];
        playerEntries := [];
        resourceEntries := [];
        mysteryBoxEntries := [];
        explorationAreaEntries := [];
        resourceNodeEntries := [];
        battleEntries := [];
        wearableItemEntries := [];
        marketplaceListings := [];
        tradeOffers := [];
        playerStashes := [];
        felTokens := [];
        mintRequests := [];
        felPackages := [];
        felPurchases := [];
        petGangs := [];
        gangBattles := [];
        
        // Initialize default exploration areas
        initializeExplorationAreas();
        
        // Initialize treasury for production (imaginary deposit)
        initializeTreasury();
        
        // Initialize FEL packages
        initializeFELPackages();
    };
    
    // Helper functions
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
    
    private func generateRandomAppearance(petType: PetType, petId: Nat) : PetAppearance {
        let seed = Int.abs(Time.now() + petId);
        
        {
            head = 1 + (seed % 5);              // 1-5 head variations
            body = 1 + ((seed / 10) % 5);       // 1-5 body variations  
            arms = 1 + ((seed / 100) % 5);      // 1-5 arms variations
            feet = 1 + ((seed / 1000) % 5);     // 1-5 feet variations
            hands = 1 + ((seed / 10000) % 5);   // 1-5 hands variations
            colorScheme = 1 + ((seed / 100000) % 10); // 1-10 color schemes
        }
    };
    
    private func generateNFTMetadata(pet: Pet) : NFTMetadata {
        let rarityScore = calculateRarityScore(pet.appearance);
        let rarityText = getRarityText(rarityScore);
        
        let attributes = [
            ("Pet Type", petTypeToText(pet.petType)),
            ("Level", Nat.toText(pet.level)),
            ("Head", "Style " # Nat.toText(pet.appearance.head)),
            ("Body", "Style " # Nat.toText(pet.appearance.body)),
            ("Arms", "Style " # Nat.toText(pet.appearance.arms)),
            ("Feet", "Style " # Nat.toText(pet.appearance.feet)),
            ("Hands", "Style " # Nat.toText(pet.appearance.hands)),
            ("Color Scheme", "Palette " # Nat.toText(pet.appearance.colorScheme)),
            ("Attack", Nat.toText(pet.attack)),
            ("Defense", Nat.toText(pet.defense)),
            ("Health", Nat.toText(pet.maxHealth)),
            ("Rarity", rarityText),
            ("Rarity Score", Nat.toText(rarityScore))
        ];
        
        let imageData = generatePetImageData(pet.appearance, pet.petType);
        
        {
            tokenId = pet.id;
            name = pet.name # " #" # Nat.toText(pet.id);
            description = "A unique CryptoPet from the " # petTypeToText(pet.petType) # " elemental family. This pet has distinctive " # rarityText # " traits and is ready for adventure!";
            image = imageData;
            attributes = attributes;
            rarity = rarityText;
        }
    };
    
    private func calculateRarityScore(appearance: PetAppearance) : Nat {
        // Calculate rarity based on trait combinations
        // More unique combinations = higher rarity score
        let baseScore = 100;
        
        // Special combinations bonus
        var bonus = 0;
        
        // Matching parts bonus (all same style)
        if (appearance.head == appearance.body and appearance.body == appearance.arms and 
            appearance.arms == appearance.feet and appearance.feet == appearance.hands) {
            bonus += 50; // Perfect match set
        };
        
        // Rare color schemes
        if (appearance.colorScheme >= 8) {
            bonus += 25; // Rare color
        } else if (appearance.colorScheme >= 6) {
            bonus += 10; // Uncommon color
        };
        
        // Edge case combinations
        if (appearance.head == 5 and appearance.body == 1) {
            bonus += 30; // Contrasting combo
        };
        
        baseScore + bonus
    };
    
    private func getRarityText(score: Nat) : Text {
        if (score >= 180) { "Legendary" }
        else if (score >= 150) { "Epic" }
        else if (score >= 125) { "Rare" }
        else if (score >= 110) { "Uncommon" }
        else { "Common" }
    };
    
    private func petTypeToText(petType: PetType) : Text {
        switch (petType) {
            case (#Fire) { "Fire" };
            case (#Water) { "Water" };
            case (#Earth) { "Earth" };
            case (#Air) { "Air" };
        }
    };
    
    private func generatePetImageData(appearance: PetAppearance, petType: PetType) : Text {
        // Generate SVG or return IPFS hash based on traits
        // For now, return a descriptive data URL that could be used to generate images
        let typeColor = switch (petType) {
            case (#Fire) { "#FF6B35" };
            case (#Water) { "#4A90E2" };
            case (#Earth) { "#8B7355" };
            case (#Air) { "#A8E6CF" };
        };
        
        let colorSchemeCode = switch (appearance.colorScheme) {
            case (1) { "#FF0000,#FFAA00" };  // Red-Orange
            case (2) { "#0066FF,#00AAFF" };  // Blue
            case (3) { "#00FF66,#66FF99" };  // Green
            case (4) { "#FF6600,#FFCC00" };  // Orange-Yellow
            case (5) { "#9900FF,#CC66FF" };  // Purple
            case (6) { "#FF0066,#FF6699" };  // Pink
            case (7) { "#00FFFF,#66FFFF" };  // Cyan
            case (8) { "#FFD700,#FFFF00" };  // Gold (rare)
            case (9) { "#C0C0C0,#E5E5E5" };  // Silver (rare)
            case (_) { "#000000,#333333" };   // Black (legendary)
        };
        
        // Simple data URL format - in production, this would generate actual image data
        "data:application/json,{\"pet_type\":\"" # petTypeToText(petType) # "\",\"head\":" # Nat.toText(appearance.head) # ",\"body\":" # Nat.toText(appearance.body) # ",\"arms\":" # Nat.toText(appearance.arms) # ",\"feet\":" # Nat.toText(appearance.feet) # ",\"hands\":" # Nat.toText(appearance.hands) # ",\"color_scheme\":" # Nat.toText(appearance.colorScheme) # ",\"colors\":\"" # colorSchemeCode # "\",\"base_color\":\"" # typeColor # "\"}"
    };
    
    // NFT Item Generation Functions
    private func generateRandomWearableItem(owner: Principal) : WearableItem {
        let seed = Int.abs(Time.now() + Principal.hash(owner));
        let itemId = nextWearableId;
        
        // Randomly select item type and slot
        let slotType = (seed % 5);
        let (slot, itemType) = switch (slotType) {
            case (0) { (#Head, #Hat(1 + ((seed / 10) % 5))) };
            case (1) {
                if ((seed / 100) % 2 == 0) {
                    (#Body, #Jacket(1 + ((seed / 10) % 5)))
                } else {
                    (#Body, #Shirt(1 + ((seed / 10) % 5)))
                }
            };
            case (2) { (#Hands, #Gloves(1 + ((seed / 10) % 5))) };
            case (3) { (#Feet, #Shoes(1 + ((seed / 10) % 5))) };
            case (_) { (#Eyes, #Glasses(1 + ((seed / 10) % 5))) };
        };
        
        let appearance = generateItemAppearance(seed);
        let rarity = generateItemRarity(appearance);
        let (name, description) = generateItemNameAndDescription(itemType, appearance, rarity);
        let (attackBonus, defenseBonus, healthBonus, energyBonus) = generateItemStats(rarity, itemType);
        
        {
            id = itemId;
            name = name;
            description = description;
            slot = slot;
            itemType = itemType;
            appearance = appearance;
            rarity = rarity;
            attackBonus = attackBonus;
            defenseBonus = defenseBonus;
            healthBonus = healthBonus;
            energyBonus = energyBonus;
            owner = owner;
            nftMetadata = null;
        }
    };
    
    private func generateItemAppearance(seed: Int) : ItemAppearance {
        {
            variation = 1 + ((seed / 10) % 5);     // 1-5 style variations
            colorScheme = 1 + ((seed / 100) % 10); // 1-10 color schemes
            pattern = 1 + ((seed / 1000) % 8);     // 1-8 patterns
            material = 1 + ((seed / 10000) % 6);   // 1-6 materials
        }
    };
    
    private func generateItemRarity(appearance: ItemAppearance) : MysteryBoxTier {
        var rarityScore = 0;
        
        // Rare variations (4-5)
        if (appearance.variation >= 4) { rarityScore += 20 };
        
        // Rare color schemes (8-10)
        if (appearance.colorScheme >= 8) { rarityScore += 30 }
        else if (appearance.colorScheme >= 6) { rarityScore += 15 };
        
        // Rare patterns (7-8)
        if (appearance.pattern >= 7) { rarityScore += 25 };
        
        // Premium materials (5-6)
        if (appearance.material >= 5) { rarityScore += 20 };
        
        // Perfect combinations
        if (appearance.variation == 5 and appearance.colorScheme == 10) {
            rarityScore += 50; // Ultra rare combo
        };
        
        if (rarityScore >= 80) { #Unique }
        else if (rarityScore >= 50) { #Legendary }
        else if (rarityScore >= 25) { #Rare }
        else if (rarityScore >= 10) { #Common }
        else { #Common }
    };
    
    private func generateItemNameAndDescription(itemType: ItemType, appearance: ItemAppearance, rarity: MysteryBoxTier) : (Text, Text) {
        let rarityPrefix = switch (rarity) {
            case (#Unique) { "Legendary" };
            case (#Legendary) { "Epic" };
            case (#Rare) { "Rare" };
            case (#Common) { "Common" };
        };
        
        let materialName = switch (appearance.material) {
            case (1) { "Cotton" };
            case (2) { "Leather" };
            case (3) { "Silk" };
            case (4) { "Velvet" };
            case (5) { "Diamond" };
            case (_) { "Platinum" };
        };
        
        let patternName = switch (appearance.pattern) {
            case (1) { "Plain" };
            case (2) { "Striped" };
            case (3) { "Dotted" };
            case (4) { "Checkered" };
            case (5) { "Floral" };
            case (6) { "Geometric" };
            case (7) { "Holographic" };
            case (_) { "Mystical" };
        };
        
        let (typeName, typeDescription) = switch (itemType) {
            case (#Hat(v)) { ("Hat Style " # Nat.toText(v), "A stylish hat that provides protection and flair") };
            case (#Jacket(v)) { ("Jacket Style " # Nat.toText(v), "A fashionable jacket for warmth and defense") };
            case (#Shirt(v)) { ("Shirt Style " # Nat.toText(v), "A comfortable shirt for everyday adventures") };
            case (#Gloves(v)) { ("Gloves Style " # Nat.toText(v), "Protective gloves that enhance grip and dexterity") };
            case (#Shoes(v)) { ("Shoes Style " # Nat.toText(v), "Sturdy shoes for all terrain exploration") };
            case (#Glasses(v)) { ("Glasses Style " # Nat.toText(v), "Fashionable eyewear with special properties") };
        };
        
        let fullName = rarityPrefix # " " # patternName # " " # materialName # " " # typeName;
        let fullDescription = typeDescription # ". Made from premium " # materialName # " with a " # patternName # " pattern. This " # rarityPrefix # " item provides unique bonuses to your pet.";
        
        (fullName, fullDescription)
    };
    
    private func generateItemStats(rarity: MysteryBoxTier, itemType: ItemType) : (Nat, Nat, Nat, Nat) {
        let baseStats = switch (rarity) {
            case (#Unique) { (15, 15, 25, 20) };    // Attack, Defense, Health, Energy
            case (#Legendary) { (10, 10, 15, 15) };
            case (#Rare) { (6, 6, 10, 10) };
            case (#Common) { (3, 3, 5, 5) };
        };
        
        // Item type bonuses
        let (attackBonus, defenseBonus, healthBonus, energyBonus) = switch (itemType) {
            case (#Hat(_)) { (baseStats.0, baseStats.1 + 2, baseStats.2, baseStats.3) };     // Defense focus
            case (#Jacket(_)) { (baseStats.0 + 1, baseStats.1 + 3, baseStats.2 + 5, baseStats.3) }; // Balanced defense + health
            case (#Shirt(_)) { (baseStats.0, baseStats.1, baseStats.2 + 3, baseStats.3 + 2) };  // Health + energy focus
            case (#Gloves(_)) { (baseStats.0 + 4, baseStats.1, baseStats.2, baseStats.3 + 1) }; // Attack focus
            case (#Shoes(_)) { (baseStats.0 + 1, baseStats.1 + 1, baseStats.2, baseStats.3 + 3) }; // Speed/energy focus
            case (#Glasses(_)) { (baseStats.0 + 2, baseStats.1, baseStats.2 + 1, baseStats.3 + 2) }; // Balanced
        };
        
        (attackBonus, defenseBonus, healthBonus, energyBonus)
    };
    
    private func generateItemNFTMetadata(item: WearableItem) : ItemNFTMetadata {
        let rarityScore = calculateItemRarityScore(item.appearance);
        let rarityText = getRarityText(rarityScore);
        
        let itemTypeName = switch (item.itemType) {
            case (#Hat(_)) { "Hat" };
            case (#Jacket(_)) { "Jacket" };
            case (#Shirt(_)) { "Shirt" };
            case (#Gloves(_)) { "Gloves" };
            case (#Shoes(_)) { "Shoes" };
            case (#Glasses(_)) { "Glasses" };
        };
        
        let materialName = switch (item.appearance.material) {
            case (1) { "Cotton" };
            case (2) { "Leather" };
            case (3) { "Silk" };
            case (4) { "Velvet" };
            case (5) { "Diamond" };
            case (_) { "Platinum" };
        };
        
        let patternName = switch (item.appearance.pattern) {
            case (1) { "Plain" };
            case (2) { "Striped" };
            case (3) { "Dotted" };
            case (4) { "Checkered" };
            case (5) { "Floral" };
            case (6) { "Geometric" };
            case (7) { "Holographic" };
            case (_) { "Mystical" };
        };
        
        let attributes = [
            ("Item Type", itemTypeName),
            ("Variation", "Style " # Nat.toText(item.appearance.variation)),
            ("Material", materialName),
            ("Pattern", patternName),
            ("Color Scheme", "Palette " # Nat.toText(item.appearance.colorScheme)),
            ("Attack Bonus", "+" # Nat.toText(item.attackBonus)),
            ("Defense Bonus", "+" # Nat.toText(item.defenseBonus)),
            ("Health Bonus", "+" # Nat.toText(item.healthBonus)),
            ("Energy Bonus", "+" # Nat.toText(item.energyBonus)),
            ("Rarity", rarityText),
            ("Rarity Score", Nat.toText(rarityScore))
        ];
        
        let imageData = generateItemImageData(item.appearance, item.itemType);
        
        {
            tokenId = item.id;
            name = item.name # " #" # Nat.toText(item.id);
            description = item.description;
            image = imageData;
            attributes = attributes;
            rarity = rarityText;
            itemType = itemTypeName;
        }
    };
    
    private func calculateItemRarityScore(appearance: ItemAppearance) : Nat {
        var score = 100;
        
        // Variation rarity
        if (appearance.variation >= 4) { score += 20 };
        
        // Color scheme rarity
        if (appearance.colorScheme >= 8) { score += 30 }
        else if (appearance.colorScheme >= 6) { score += 15 };
        
        // Pattern rarity
        if (appearance.pattern >= 7) { score += 25 };
        
        // Material rarity
        if (appearance.material >= 5) { score += 20 };
        
        // Perfect combo bonus
        if (appearance.variation == 5 and appearance.colorScheme == 10 and appearance.pattern == 8) {
            score += 100; // Ultra legendary
        };
        
        score
    };
    
    private func generateItemImageData(appearance: ItemAppearance, itemType: ItemType) : Text {
        let itemTypeStr = switch (itemType) {
            case (#Hat(v)) { "hat_" # Nat.toText(v) };
            case (#Jacket(v)) { "jacket_" # Nat.toText(v) };
            case (#Shirt(v)) { "shirt_" # Nat.toText(v) };
            case (#Gloves(v)) { "gloves_" # Nat.toText(v) };
            case (#Shoes(v)) { "shoes_" # Nat.toText(v) };
            case (#Glasses(v)) { "glasses_" # Nat.toText(v) };
        };
        
        let colorCode = switch (appearance.colorScheme) {
            case (1) { "#FF0000" };  // Red
            case (2) { "#0066FF" };  // Blue
            case (3) { "#00FF66" };  // Green
            case (4) { "#FF6600" };  // Orange
            case (5) { "#9900FF" };  // Purple
            case (6) { "#FF0066" };  // Pink
            case (7) { "#00FFFF" };  // Cyan
            case (8) { "#FFD700" };  // Gold
            case (9) { "#C0C0C0" };  // Silver
            case (_) { "#000000" };  // Black
        };
        
        "data:application/json,{\"item_type\":\"" # itemTypeStr # "\",\"variation\":" # Nat.toText(appearance.variation) # ",\"color_scheme\":" # Nat.toText(appearance.colorScheme) # ",\"pattern\":" # Nat.toText(appearance.pattern) # ",\"material\":" # Nat.toText(appearance.material) # ",\"color\":\"" # colorCode # "\"}"
    };
    
    private func generateMysteryBoxTier() : MysteryBoxTier {
        let seed = Int.abs(Time.now()) % 1000;
        if (seed < 5) { #Unique }        // 0.5%
        else if (seed < 50) { #Legendary } // 4.5%  
        else if (seed < 300) { #Rare }     // 25%
        else { #Common }                   // 70%
    };
    
    private func restorePlayerEnergy(player: Player) : Player {
        let currentTime = Time.now();
        let timeSinceRestore = currentTime - player.lastEnergyRestore;
        
        if (timeSinceRestore >= ENERGY_RESTORE_INTERVAL) {
            let energyToRestore = Nat.min(player.maxExplorationEnergy - player.explorationEnergy, ENERGY_RESTORE_AMOUNT);
            {
                player with
                explorationEnergy = player.explorationEnergy + energyToRestore;
                lastEnergyRestore = currentTime;
            }
        } else { player }
    };
    
    private func initializeExplorationAreas() {
        // Initialize default exploration areas
        let forestArea: ExplorationArea = {
            id = 1;
            biome = #Forest;
            name = "Whispering Woods";
            description = "A peaceful forest filled with fruit trees and small creatures";
            requiredLevel = 1;
            isHidden = false;
            discoveredBy = [];
            resourceNodes = [1, 2, 3];
            minigames = [#TreeShaking, #TreasureHunt];
        };
        
        let desertArea: ExplorationArea = {
            id = 2;
            biome = #Desert;
            name = "Crystal Dunes";
            description = "Harsh desert with hidden oases and crystal formations";
            requiredLevel = 5;
            isHidden = false;
            discoveredBy = [];
            resourceNodes = [4, 5];
            minigames = [#RockMining, #CrystalHarvest];
        };
        
        let oceanArea: ExplorationArea = {
            id = 3;
            biome = #Ocean;
            name = "Coral Lagoon";
            description = "Crystal clear waters teeming with marine life";
            requiredLevel = 8;
            isHidden = false;
            discoveredBy = [];
            resourceNodes = [6, 7];
            minigames = [#FishCatching];
        };
        
        let mysticArea: ExplorationArea = {
            id = 4;
            biome = #MysticLand;
            name = "Ethereal Realm";
            description = "A magical dimension where reality bends and rare treasures await";
            requiredLevel = 15;
            isHidden = true;
            discoveredBy = [];
            resourceNodes = [8, 9, 10];
            minigames = [#CrystalHarvest, #TreasureHunt];
        };
        
        explorationAreas.put(1, forestArea);
        explorationAreas.put(2, desertArea);
        explorationAreas.put(3, oceanArea);
        explorationAreas.put(4, mysticArea);
        nextAreaId := 5;
        
        // Initialize resource nodes
        initializeResourceNodes();
    };
    
    private func initializeResourceNodes() {
        // Forest nodes
        let fruitNode: ResourceNode = {
            id = 1;
            resourceType = #Food(#BasicFood);
            biome = #Forest;
            lastHarvested = 0;
            harvestCooldown = 1800; // 30 minutes
            requiredMinigame = #TreeShaking;
            harvestCount = 0;
        };
        
        let woodNode: ResourceNode = {
            id = 2;
            resourceType = #Material(#Wood);
            biome = #Forest;
            lastHarvested = 0;
            harvestCooldown = 3600; // 1 hour
            requiredMinigame = #TreeShaking;
            harvestCount = 0;
        };
        
        let forestTreasure: ResourceNode = {
            id = 3;
            resourceType = #Potion(#HealthPotion);
            biome = #Forest;
            lastHarvested = 0;
            harvestCooldown = 7200; // 2 hours
            requiredMinigame = #TreasureHunt;
            harvestCount = 0;
        };
        
        // Desert nodes  
        let stoneNode: ResourceNode = {
            id = 4;
            resourceType = #Material(#Stone);
            biome = #Desert;
            lastHarvested = 0;
            harvestCooldown = 5400; // 1.5 hours
            requiredMinigame = #RockMining;
            harvestCount = 0;
        };
        
        let crystalNode: ResourceNode = {
            id = 5;
            resourceType = #Material(#Crystal);
            biome = #Desert;
            lastHarvested = 0;
            harvestCooldown = 10800; // 3 hours
            requiredMinigame = #CrystalHarvest;
            harvestCount = 0;
        };
        
        // Ocean nodes
        let fishNode: ResourceNode = {
            id = 6;
            resourceType = #Food(#PremiumFood);
            biome = #Ocean;
            lastHarvested = 0;
            harvestCooldown = 2700; // 45 minutes
            requiredMinigame = #FishCatching;
            harvestCount = 0;
        };
        
        let pearlNode: ResourceNode = {
            id = 7;
            resourceType = #Cosmetic(#Accessory("Pearl Necklace"));
            biome = #Ocean;
            lastHarvested = 0;
            harvestCooldown = 14400; // 4 hours
            requiredMinigame = #FishCatching;
            harvestCount = 0;
        };
        
        // Mystic Land nodes (rare)
        let magicOreNode: ResourceNode = {
            id = 8;
            resourceType = #Material(#MagicOre);
            biome = #MysticLand;
            lastHarvested = 0;
            harvestCooldown = 21600; // 6 hours
            requiredMinigame = #CrystalHarvest;
            harvestCount = 0;
        };
        
        let rareFoodNode: ResourceNode = {
            id = 9;
            resourceType = #Food(#RareFood);
            biome = #MysticLand;
            lastHarvested = 0;
            harvestCooldown = 18000; // 5 hours
            requiredMinigame = #TreasureHunt;
            harvestCount = 0;
        };
        
        let experiencePotionNode: ResourceNode = {
            id = 10;
            resourceType = #Potion(#ExperiencePotion);
            biome = #MysticLand;
            lastHarvested = 0;
            harvestCooldown = 25200; // 7 hours
            requiredMinigame = #CrystalHarvest;
            harvestCount = 0;
        };
        
        // Store all nodes
        let nodes = [fruitNode, woodNode, forestTreasure, stoneNode, crystalNode, fishNode, pearlNode, magicOreNode, rareFoodNode, experiencePotionNode];
        for (node in nodes.vals()) {
            resourceNodes.put(node.id, node);
        };
        nextNodeId := 11;
    };
    
    private func initializeTreasury() {
        if (not treasuryInitialized) {
            // Simulate initial treasury deposit for production phase
            gameTreasury := INITIAL_TREASURY_DEPOSIT;
            treasuryInitialized := true;
        }
    };
    
    private func initializeFELPackages() {
        // Create default FEL token packages for marketplace
        let starterPackage: FELPackage = {
            id = 1;
            name = "Starter Pack";
            description = "Perfect for new DfinyFelps players! Get started with essential FEL tokens.";
            felAmount = 100;
            bonusPercentage = 0;
            icpPrice = 5000000; // 0.05 ICP
            isActive = true;
            packageType = #Starter;
            createdAt = Time.now();
        };
        
        let standardPackage: FELPackage = {
            id = 2;
            name = "Standard Pack";
            description = "Great value FEL package with a small bonus for regular players.";
            felAmount = 500;
            bonusPercentage = 5; // 5% bonus = 25 extra FEL
            icpPrice = 20000000; // 0.2 ICP
            isActive = true;
            packageType = #Standard;
            createdAt = Time.now();
        };
        
        let premiumPackage: FELPackage = {
            id = 3;
            name = "Premium Pack";
            description = "Premium FEL package with good bonus for serious players.";
            felAmount = 1200;
            bonusPercentage = 10; // 10% bonus = 120 extra FEL
            icpPrice = 40000000; // 0.4 ICP
            isActive = true;
            packageType = #Premium;
            createdAt = Time.now();
        };
        
        let megaPackage: FELPackage = {
            id = 4;
            name = "Mega Pack";
            description = "Huge FEL package with great bonus for power players.";
            felAmount = 3000;
            bonusPercentage = 15; // 15% bonus = 450 extra FEL
            icpPrice = 90000000; // 0.9 ICP
            isActive = true;
            packageType = #Mega;
            createdAt = Time.now();
        };
        
        let legendaryPackage: FELPackage = {
            id = 5;
            name = "Legendary Pack";
            description = "Ultimate FEL package with massive bonus for elite players!";
            felAmount = 8000;
            bonusPercentage = 25; // 25% bonus = 2000 extra FEL
            icpPrice = 200000000; // 2.0 ICP
            isActive = true;
            packageType = #Legendary;
            createdAt = Time.now();
        };
        
        felPackagesMap.put(1, starterPackage);
        felPackagesMap.put(2, standardPackage);
        felPackagesMap.put(3, premiumPackage);
        felPackagesMap.put(4, megaPackage);
        felPackagesMap.put(5, legendaryPackage);
        
        nextPackageId := 6;
    };
    
    // ===== FEL TOKEN MINTING SYSTEM =====
    
    // Treasury-controlled minting functions (only game owner can call)
    public func mintFELAsset(recipient: Principal, tokenType: FELTokenType) : async Result.Result<Nat, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game treasury can mint FEL tokens");
        };
        
        let metadata = generateFELTokenMetadata(tokenType);
        let felToken: FELToken = {
            id = nextFELTokenId;
            owner = recipient;
            tokenType = tokenType;
            mintedAt = Time.now();
            mintedBy = msg.caller;
            metadata = metadata;
        };
        
        felTokensMap.put(nextFELTokenId, felToken);
        
        // Update treasury statistics
        switch (tokenType) {
            case (#Pet(_)) { totalPetsMinted += 1 };
            case (#WearableItem(_)) { totalItemsMinted += 1 };
            case (#Resource(_)) { totalResourcesMinted += 1 };
            case (#GameCurrency(amount)) { totalFELMinted += amount };
        };
        
        // Add to recipient's stash
        switch (stashes.get(recipient)) {
            case (?stash) {
                let updatedStash = {
                    stash with
                    felTokens = Array.append(stash.felTokens, [nextFELTokenId]);
                };
                stashes.put(recipient, updatedStash);
            };
            case null {
                // Create new stash for recipient
                let newStash: PlayerStash = {
                    owner = recipient;
                    pets = [];
                    wearableItems = [];
                    resources = [];
                    icpBalance = 0;
                    felBalance = 0;
                    felTokens = [nextFELTokenId];
                    lastSyncTime = Time.now();
                    gameSessionActive = false;
                };
                stashes.put(recipient, newStash);
            };
        };
        
        nextFELTokenId += 1;
        #ok(felToken.id)
    };
    
    public func batchMintFELAssets(recipients: [Principal], tokenTypes: [FELTokenType]) : async Result.Result<[Nat], Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game treasury can mint FEL tokens");
        };
        
        if (recipients.size() != tokenTypes.size()) {
            return #err("Recipients and token types arrays must have the same length");
        };
        
        var mintedTokens: [Nat] = [];
        
        for (i in Iter.range(0, recipients.size() - 1)) {
            let recipient = recipients[i];
            let tokenType = tokenTypes[i];
            
            let result = await mintFELAsset(recipient, tokenType);
            switch (result) {
                case (#ok(tokenId)) {
                    mintedTokens := Array.append(mintedTokens, [tokenId]);
                };
                case (#err(error)) {
                    return #err("Failed to mint token for " # Principal.toText(recipient) # ": " # error);
                };
            };
        };
        
        #ok(mintedTokens)
    };
    
    // Player mint request system
    public func requestMint(tokenType: FELTokenType) : async Result.Result<Nat, Text> {
        let mintRequest: MintRequest = {
            id = nextMintRequestId;
            requester = msg.caller;
            tokenType = tokenType;
            requestedAt = Time.now();
            status = #Pending;
            approvedBy = null;
            processedAt = null;
        };
        
        mintRequestsMap.put(nextMintRequestId, mintRequest);
        nextMintRequestId += 1;
        
        #ok(mintRequest.id)
    };
    
    public func approveMintRequest(requestId: Nat) : async Result.Result<Text, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game treasury can approve mint requests");
        };
        
        switch (mintRequestsMap.get(requestId)) {
            case (?request) {
                if (request.status != #Pending) {
                    return #err("Request is not pending");
                };
                
                // Mint the token
                let mintResult = await mintFELAsset(request.requester, request.tokenType);
                
                switch (mintResult) {
                    case (#ok(tokenId)) {
                        let updatedRequest = {
                            request with
                            status = #Minted;
                            approvedBy = ?msg.caller;
                            processedAt = ?Time.now();
                        };
                        mintRequestsMap.put(requestId, updatedRequest);
                        #ok("Mint request approved and token minted with ID: " # Nat.toText(tokenId))
                    };
                    case (#err(error)) {
                        #err("Failed to mint token: " # error)
                    };
                }
            };
            case null { #err("Mint request not found") };
        };
    };
    
    public func rejectMintRequest(requestId: Nat, reason: Text) : async Result.Result<Text, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game treasury can reject mint requests");
        };
        
        switch (mintRequestsMap.get(requestId)) {
            case (?request) {
                if (request.status != #Pending) {
                    return #err("Request is not pending");
                };
                
                let updatedRequest = {
                    request with
                    status = #Rejected;
                    approvedBy = ?msg.caller;
                    processedAt = ?Time.now();
                };
                mintRequestsMap.put(requestId, updatedRequest);
                #ok("Mint request rejected: " # reason)
            };
            case null { #err("Mint request not found") };
        };
    };
    
    private func generateFELTokenMetadata(tokenType: FELTokenType) : TokenMetadata {
        switch (tokenType) {
            case (#Pet(pet)) {
                {
                    name = pet.name # " #" # Nat.toText(pet.id);
                    description = "A unique DfinyFelps pet from the " # petTypeToText(pet.petType) # " elemental family. This NFT pet is ready for adventure in the DfinyFelps universe!";
                    image = generatePetImageData(pet.appearance, pet.petType);
                    attributes = [
                        ("Game", "DfinyFelps"),
                        ("Type", "Pet"),
                        ("Element", petTypeToText(pet.petType)),
                        ("Level", Nat.toText(pet.level)),
                        ("Attack", Nat.toText(pet.attack)),
                        ("Defense", Nat.toText(pet.defense)),
                        ("Health", Nat.toText(pet.maxHealth))
                    ];
                    collection = "DfinyFelps Pets";
                    rarity = getRarityText(calculateRarityScore(pet.appearance));
                }
            };
            case (#WearableItem(item)) {
                {
                    name = item.name # " #" # Nat.toText(item.id);
                    description = "A unique wearable item from DfinyFelps. " # item.description;
                    image = generateItemImageData(item.appearance, item.itemType);
                    attributes = [
                        ("Game", "DfinyFelps"),
                        ("Type", "Wearable Item"),
                        ("Attack Bonus", "+" # Nat.toText(item.attackBonus)),
                        ("Defense Bonus", "+" # Nat.toText(item.defenseBonus)),
                        ("Health Bonus", "+" # Nat.toText(item.healthBonus)),
                        ("Energy Bonus", "+" # Nat.toText(item.energyBonus))
                    ];
                    collection = "DfinyFelps Wearables";
                    rarity = getRarityText(calculateItemRarityScore(item.appearance));
                }
            };
            case (#Resource(resource)) {
                {
                    name = "DfinyFelps " # resource.description # " #" # Nat.toText(resource.id);
                    description = "A valuable resource from the DfinyFelps universe. " # resource.description;
                    image = "data:application/json,{\"resource_type\":\"" # resource.description # "\",\"rarity\":\"" # getRarityText(resource.effectPower) # "\"}";
                    attributes = [
                        ("Game", "DfinyFelps"),
                        ("Type", "Resource"),
                        ("Effect Power", Nat.toText(resource.effectPower)),
                        ("Quantity", Nat.toText(resource.quantity))
                    ];
                    collection = "DfinyFelps Resources";
                    rarity = getRarityText(resource.effectPower);
                }
            };
            case (#GameCurrency(amount)) {
                {
                    name = "FEL Token " # Nat.toText(amount);
                    description = "FEL is the native currency of DfinyFelps, used for all in-game transactions and trading.";
                    image = "data:application/json,{\"token_type\":\"FEL\",\"amount\":" # Nat.toText(amount) # ",\"color\":\"#FFD700\"}";
                    attributes = [
                        ("Game", "DfinyFelps"),
                        ("Type", "Game Currency"),
                        ("Amount", Nat.toText(amount)),
                        ("Symbol", "FEL")
                    ];
                    collection = "DfinyFelps FEL Tokens";
                    rarity = "Currency";
                }
            };
        }
    };
    
    // Public Functions
    public func initializePlayer() : async Result.Result<Player, Text> {
        switch (players.get(msg.caller)) {
            case (?existingPlayer) {
                let restoredPlayer = restorePlayerEnergy(existingPlayer);
                let updatedPlayer = {
                    restoredPlayer with
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                #ok(updatedPlayer)
            };
            case null {
                let commission = collectTreasuryCommission(50000000); // 0.5 ICP starter
                let netStarterBalance = 50000000 - commission;
                
                let newPlayer: Player = {
                    principal = msg.caller;
                    pets = [];
                    resources = [];
                    mysteryBoxes = [];
                    wearableItems = [];
                    icpBalance = netStarterBalance;
                    level = 1;
                    experience = 0;
                    explorationEnergy = MAX_EXPLORATION_ENERGY;
                    maxExplorationEnergy = MAX_EXPLORATION_ENERGY;
                    discoveredAreas = [1]; // Start with forest unlocked
                    createdAt = Time.now();
                    lastActive = Time.now();
                    lastEnergyRestore = Time.now();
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
                    return #err("Insufficient ICP balance to adopt a pet.");
                };
                
                let (health, attack, defense) = generateRandomStats(petType);
                let appearance = generateRandomAppearance(petType, nextPetId);
                let equipment: PetEquipment = {
                    head = null;
                    body = null;
                    hands = null;
                    feet = null;
                    eyes = null;
                };
                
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
                    energy = 100;
                    maxEnergy = 100;
                    owner = msg.caller;
                    lastFed = Time.now();
                    lastExplored = 0;
                    equipment = equipment;
                    appearance = appearance;
                    nftMetadata = null; // Will be generated when requested
                    explorationPoints = 0;
                };
                
                pets.put(nextPetId, newPet);
                nextPetId += 1;
                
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
    
    public func exploreArea(petId: Nat, areaId: Nat) : async Result.Result<Text, Text> {
        switch (players.get(msg.caller), pets.get(petId), explorationAreas.get(areaId)) {
            case (?player, ?pet, ?area) {
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                let restoredPlayer = restorePlayerEnergy(player);
                if (restoredPlayer.explorationEnergy < EXPLORATION_ENERGY_COST) {
                    return #err("Not enough exploration energy. Energy restores over time.");
                };
                
                if (pet.level < area.requiredLevel) {
                    return #err("Pet level too low for this area");
                };
                
                // Check if area is discovered
                let isDiscovered = Array.find<Nat>(restoredPlayer.discoveredAreas, func(id) = id == areaId);
                if (area.isHidden and isDiscovered == null) {
                    return #err("This hidden area hasn't been discovered yet");
                };
                
                // Consume energy and update pet
                let updatedPet = {
                    pet with
                    lastExplored = Time.now();
                    experience = pet.experience + 10;
                    explorationPoints = pet.explorationPoints + 1;
                };
                pets.put(petId, updatedPet);
                
                let updatedPlayer = {
                    restoredPlayer with
                    explorationEnergy = restoredPlayer.explorationEnergy - EXPLORATION_ENERGY_COST;
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                
                #ok("Successfully explored " # area.name # "! Your pet gained experience.")
            };
            case (_, _, _) { #err("Player, pet, or area not found") };
        };
    };
    
    public func playMinigame(petId: Nat, nodeId: Nat, minigame: MinigameType) : async Result.Result<MinigameResult, Text> {
        switch (players.get(msg.caller), pets.get(petId), resourceNodes.get(nodeId)) {
            case (?player, ?pet, ?node) {
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                if (pet.energy < 20) {
                    return #err("Pet doesn't have enough energy for this minigame");
                };
                
                let currentTime = Time.now();
                if (currentTime - node.lastHarvested < node.harvestCooldown * 1000000000) {
                    return #err("Resource node is still recovering");
                };
                
                // Simulate minigame success based on pet stats and random chance
                let seed = Int.abs(currentTime) % 100;
                let successChance = Nat.min(50 + pet.level * 2, 90);
                let success = seed < successChance;
                
                let resourcesFound: [Resource] = if (success) {
                    [createRandomResource(node.resourceType)]
                } else { [] };
                
                let expGained = if (success) 15 else 5;
                let mysteryBoxChance = success and (seed < 10); // 10% chance for mystery box on success
                
                // Update pet energy and experience
                let updatedPet = {
                    pet with
                    energy = pet.energy - 20;
                    experience = pet.experience + expGained;
                };
                pets.put(petId, updatedPet);
                
                // Update resource node
                let updatedNode = {
                    node with
                    lastHarvested = currentTime;
                    harvestCount = node.harvestCount + 1;
                };
                resourceNodes.put(nodeId, updatedNode);
                
                // Add resources to player inventory
                if (resourcesFound.size() > 0) {
                    let resourceIds = Array.map<Resource, Nat>(resourcesFound, func(r) = r.id);
                    let updatedPlayer = {
                        player with
                        resources = Array.append(player.resources, resourceIds);
                        lastActive = Time.now();
                    };
                    players.put(msg.caller, updatedPlayer);
                    
                    // Store resources
                    for (resource in resourcesFound.vals()) {
                        resources.put(resource.id, resource);
                    };
                };
                
                // Create mystery box if earned
                if (mysteryBoxChance) {
                    let boxTier = generateMysteryBoxTier();
                    let mysteryBox: MysteryBox = {
                        id = nextMysteryBoxId;
                        tier = boxTier;
                        owner = msg.caller;
                        obtainedAt = currentTime;
                        isOpened = false;
                    };
                    mysteryBoxes.put(nextMysteryBoxId, mysteryBox);
                    nextMysteryBoxId += 1;
                    
                    switch (players.get(msg.caller)) {
                        case (?currentPlayer) {
                            let updatedPlayer = {
                                currentPlayer with
                                mysteryBoxes = Array.append(currentPlayer.mysteryBoxes, [mysteryBox.id]);
                            };
                            players.put(msg.caller, updatedPlayer);
                        };
                        case null {};
                    };
                };
                
                let result: MinigameResult = {
                    success = success;
                    resourcesFound = resourcesFound;
                    experienceGained = expGained;
                    mysteryBoxChance = mysteryBoxChance;
                };
                
                #ok(result)
            };
            case (_, _, _) { #err("Player, pet, or resource node not found") };
        };
    };
    
    private func createRandomResource(resourceType: ResourceType) : Resource {
        let id = nextResourceId;
        nextResourceId += 1;
        
        let seed = Int.abs(Time.now()) % 100;
        let rarity = if (seed < 5) #Unique
                    else if (seed < 20) #Legendary  
                    else if (seed < 50) #Rare
                    else #Common;
        
        {
            id = id;
            resourceType = resourceType;
            rarity = rarity;
            quantity = 1;
            description = getResourceDescription(resourceType, rarity);
            effectPower = getRarityPower(rarity);
        }
    };
    
    private func getResourceDescription(resourceType: ResourceType, rarity: MysteryBoxTier) : Text {
        let rarityText = switch (rarity) {
            case (#Common) "Common";
            case (#Rare) "Rare";
            case (#Legendary) "Legendary";
            case (#Unique) "Unique";
        };
        
        switch (resourceType) {
            case (#Food(_)) { rarityText # " food item that nourishes your pet" };
            case (#Material(_)) { rarityText # " crafting material" };
            case (#Potion(_)) { rarityText # " magical potion" };
            case (#Cosmetic(_)) { rarityText # " cosmetic item" };
        }
    };
    
    private func getRarityPower(rarity: MysteryBoxTier) : Nat {
        switch (rarity) {
            case (#Common) 10;
            case (#Rare) 25;
            case (#Legendary) 50;
            case (#Unique) 100;
        }
    };
    
    public func feedPetWithResource(petId: Nat, resourceId: Nat) : async Result.Result<Text, Text> {
        switch (players.get(msg.caller), pets.get(petId), resources.get(resourceId)) {
            case (?player, ?pet, ?resource) {
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                // Check if player owns the resource
                let ownsResource = Array.find<Nat>(player.resources, func(id) = id == resourceId);
                if (ownsResource == null) {
                    return #err("You don't own this resource");
                };
                
                // Check if resource is food
                let isFoodResource = switch (resource.resourceType) {
                    case (#Food(_)) true;
                    case (_) false;
                };
                
                if (not isFoodResource) {
                    return #err("This resource cannot be used as food");
                };
                
                // Apply feeding effect
                let healthRestore = resource.effectPower;
                let updatedPet = {
                    pet with
                    health = Nat.min(pet.maxHealth, pet.health + healthRestore);
                    lastFed = Time.now();
                };
                pets.put(petId, updatedPet);
                
                // Remove resource from player inventory
                let updatedResources = Array.filter<Nat>(player.resources, func(id) = id != resourceId);
                let updatedPlayer = {
                    player with
                    resources = updatedResources;
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                
                // Remove resource from storage
                resources.delete(resourceId);
                
                #ok("Pet fed successfully with " # resource.description # "! Restored " # Nat.toText(healthRestore) # " health.")
            };
            case (_, _, _) { #err("Player, pet, or resource not found") };
        };
    };
    
    public func openMysteryBox(boxId: Nat) : async Result.Result<MysteryBoxResult, Text> {
        switch (players.get(msg.caller), mysteryBoxes.get(boxId)) {
            case (?player, ?mysteryBox) {
                if (mysteryBox.owner != msg.caller) {
                    return #err("You don't own this mystery box");
                };
                
                if (mysteryBox.isOpened) {
                    return #err("Mystery box has already been opened");
                };
                
                // Check if player owns the box
                let ownsBox = Array.find<Nat>(player.mysteryBoxes, func(id) = id == boxId);
                if (ownsBox == null) {
                    return #err("You don't own this mystery box");
                };
                
                // Generate loot based on tier
                let (loot, icpReward, rareFind) = generateMysteryBoxLoot(mysteryBox.tier);
                
                // Mark box as opened
                let openedBox = {
                    mysteryBox with
                    isOpened = true;
                };
                mysteryBoxes.put(boxId, openedBox);
                
                // Add rewards to player
                var updatedPlayer = player;
                var newResources: [Nat] = [];
                
                // Process loot items
                for (item in loot.vals()) {
                    switch (item) {
                        case (#Resource(resource)) {
                            resources.put(resource.id, resource);
                            newResources := Array.append(newResources, [resource.id]);
                        };
                        case (#Pet(pet)) {
                            pets.put(pet.id, pet);
                            updatedPlayer := {
                                updatedPlayer with
                                pets = Array.append(updatedPlayer.pets, [pet.id]);
                            };
                        };
                        case (#ICP(_)) {
                            // ICP is handled separately below
                        };
                        case (#Cosmetic(_)) {
                            // Cosmetics could be stored as resources or separate system
                        };
                    };
                };
                
                // Add ICP reward and resources
                updatedPlayer := {
                    updatedPlayer with
                    icpBalance = updatedPlayer.icpBalance + icpReward;
                    resources = Array.append(updatedPlayer.resources, newResources);
                    lastActive = Time.now();
                };
                players.put(msg.caller, updatedPlayer);
                
                let result: MysteryBoxResult = {
                    loot = loot;
                    icpReward = icpReward;
                    rareFind = rareFind;
                };
                
                #ok(result)
            };
            case (_, _) { #err("Player or mystery box not found") };
        };
    };
    
    private func generateMysteryBoxLoot(tier: MysteryBoxTier) : ([LootItem], Nat, Bool) {
        let seed = Int.abs(Time.now());
        var loot: [LootItem] = [];
        var icpReward: Nat = 0;
        var rareFind: Bool = false;
        
        switch (tier) {
            case (#Common) {
                // Common: 1-2 basic resources, small ICP reward
                let resourceCount = 1 + (seed % 2);
                icpReward := 1000000 + Nat.fromInt(seed % 2000000); // 0.01-0.03 ICP
                
                for (i in Iter.range(0, resourceCount - 1)) {
                    let resource = createRandomResource(#Food(#BasicFood));
                    loot := Array.append(loot, [#Resource(resource)]);
                };
            };
            case (#Rare) {
                // Rare: 2-3 resources, moderate ICP reward, small pet chance
                let resourceCount = 2 + (seed % 2);
                icpReward := 5000000 + Nat.fromInt(seed % 5000000); // 0.05-0.1 ICP
                
                for (i in Iter.range(0, resourceCount - 1)) {
                    let resourceType = if ((seed + i) % 3 == 0) #Material(#Stone) else #Food(#PremiumFood);
                    let resource = createRandomResource(resourceType);
                    loot := Array.append(loot, [#Resource(resource)]);
                };
                
                // 20% chance for a pet
                if (seed % 5 == 0) {
                    let petType = switch ((seed / 100) % 4) {
                        case (0) #Fire;
                        case (1) #Water;
                        case (2) #Earth;
                        case (_) #Air;
                    };
                    let (health, attack, defense) = generateRandomStats(petType);
                    let pet: Pet = {
                        id = nextPetId;
                        name = "Mystery Pet";
                        petType = petType;
                        level = 1;
                        experience = 0;
                        health = health;
                        maxHealth = health;
                        attack = attack;
                        defense = defense;
                        energy = 100;
                        maxEnergy = 100;
                        owner = msg.caller;
                        lastFed = Time.now();
                        lastExplored = 0;
                        equippedSkin = null;
                        explorationPoints = 0;
                    };
                    nextPetId += 1;
                    loot := Array.append(loot, [#Pet(pet)]);
                };
            };
            case (#Legendary) {
                // Legendary: 3-4 high-tier resources, good ICP reward, higher pet chance
                let resourceCount = 3 + (seed % 2);
                icpReward := 15000000 + Nat.fromInt(seed % 10000000); // 0.15-0.25 ICP
                rareFind := true;
                
                for (i in Iter.range(0, resourceCount - 1)) {
                    let resourceType = switch ((seed + i) % 4) {
                        case (0) #Material(#Crystal);
                        case (1) #Food(#TreatFood);
                        case (2) #Potion(#LuckPotion);
                        case (_) #Material(#Stone);
                    };
                    let resource = createRandomResource(resourceType);
                    loot := Array.append(loot, [#Resource(resource)]);
                };
                
                // 50% chance for a pet
                if (seed % 2 == 0) {
                    let petType = switch ((seed / 100) % 4) {
                        case (0) #Fire;
                        case (1) #Water;
                        case (2) #Earth;
                        case (_) #Air;
                    };
                    let (health, attack, defense) = generateRandomStats(petType);
                    let pet: Pet = {
                        id = nextPetId;
                        name = "Legendary Pet";
                        petType = petType;
                        level = 2; // Start at level 2
                        experience = 100;
                        health = health + 10;
                        maxHealth = health + 10;
                        attack = attack + 5;
                        defense = defense + 3;
                        energy = 100;
                        maxEnergy = 100;
                        owner = msg.caller;
                        lastFed = Time.now();
                        lastExplored = 0;
                        equippedSkin = null;
                        explorationPoints = 0;
                    };
                    nextPetId += 1;
                    loot := Array.append(loot, [#Pet(pet)]);
                };
            };
            case (#Unique) {
                // Unique: 4-5 premium resources, high ICP reward, guaranteed rare pet
                let resourceCount = 4 + (seed % 2);
                icpReward := 50000000 + Nat.fromInt(seed % 50000000); // 0.5-1.0 ICP
                rareFind := true;
                
                for (i in Iter.range(0, resourceCount - 1)) {
                    let resourceType = switch ((seed + i) % 5) {
                        case (0) #Material(#MagicOre);
                        case (1) #Food(#RareFood);
                        case (2) #Potion(#ExperiencePotion);
                        case (3) #Material(#Crystal);
                        case (_) #Potion(#LuckPotion);
                    };
                    let resource = createRandomResource(resourceType);
                    loot := Array.append(loot, [#Resource(resource)]);
                };
                
                // Guaranteed unique pet
                let petType = switch ((seed / 100) % 4) {
                    case (0) #Fire;
                    case (1) #Water;
                    case (2) #Earth;
                    case (_) #Air;
                };
                let (health, attack, defense) = generateRandomStats(petType);
                let pet: Pet = {
                    id = nextPetId;
                    name = "Unique Champion";
                    petType = petType;
                    level = 5; // Start at level 5
                    experience = 500;
                    health = health + 30;
                    maxHealth = health + 30;
                    attack = attack + 15;
                    defense = defense + 10;
                    energy = 120;
                    maxEnergy = 120;
                    owner = msg.caller;
                    lastFed = Time.now();
                    lastExplored = 0;
                    equippedSkin = ?"Golden Aura";
                    explorationPoints = 0;
                };
                nextPetId += 1;
                loot := Array.append(loot, [#Pet(pet)]);
            };
        };
        
        (loot, icpReward, rareFind)
    };
    
    // Battle System Functions
    public func challengePlayer(opponentId: Principal, petId: Nat) : async Result.Result<Nat, Text> {
        switch (players.get(msg.caller), players.get(opponentId), pets.get(petId)) {
            case (?challenger, ?opponent, ?pet) {
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                if (pet.health < pet.maxHealth / 2) {
                    return #err("Pet health is too low for battle");
                };
                
                if (pet.energy < 30) {
                    return #err("Pet doesn't have enough energy for battle");
                };
                
                if (opponent.pets.size() == 0) {
                    return #err("Opponent has no pets to battle with");
                };
                
                // Select opponent's first available pet with enough health
                let opponentPetId = switch (Array.find<Nat>(opponent.pets, func(id) {
                    switch (pets.get(id)) {
                        case (?opponentPet) { opponentPet.health >= opponentPet.maxHealth / 2 and opponentPet.energy >= 30 };
                        case null { false };
                    }
                })) {
                    case (?id) { id };
                    case null { return #err("Opponent has no pets available for battle") };
                };
                
                let battle: Battle = {
                    id = nextBattleId;
                    challenger = msg.caller;
                    opponent = opponentId;
                    challengerPetId = petId;
                    opponentPetId = opponentPetId;
                    status = #WaitingForOpponent;
                    rounds = [];
                    currentRound = 0;
                    challengerHealth = pet.health;
                    opponentHealth = switch (pets.get(opponentPetId)) {
                        case (?opPet) { opPet.health };
                        case null { 100 }; // fallback
                    };
                    createdAt = Time.now();
                    lastMoveAt = Time.now();
                };
                
                battles.put(nextBattleId, battle);
                nextBattleId += 1;
                
                #ok(battle.id)
            };
            case (_, _, _) { #err("Player or pet not found") };
        };
    };
    
    public func acceptBattle(battleId: Nat) : async Result.Result<Text, Text> {
        switch (battles.get(battleId)) {
            case (?battle) {
                if (battle.opponent != msg.caller) {
                    return #err("You are not the opponent in this battle");
                };
                
                if (battle.status != #WaitingForOpponent) {
                    return #err("Battle is not waiting for opponent");
                };
                
                let updatedBattle = {
                    battle with
                    status = #WaitingForChallengerMove;
                    lastMoveAt = Time.now();
                };
                battles.put(battleId, updatedBattle);
                
                #ok("Battle accepted! Waiting for challenger's first move.")
            };
            case null { #err("Battle not found") };
        };
    };
    
    public func makeBattleMove(battleId: Nat, move: BattleMove) : async Result.Result<BattleResult, Text> {
        switch (battles.get(battleId)) {
            case (?battle) {
                let isChallenger = battle.challenger == msg.caller;
                let isOpponent = battle.opponent == msg.caller;
                
                if (not isChallenger and not isOpponent) {
                    return #err("You are not part of this battle");
                };
                
                // Check if it's player's turn
                let canMove = switch (battle.status) {
                    case (#WaitingForChallengerMove) { isChallenger };
                    case (#WaitingForOpponentMove) { isOpponent };
                    case (_) { false };
                };
                
                if (not canMove) {
                    return #err("It's not your turn or battle is not in progress");
                };
                
                // Process the move and determine if round is complete
                let (updatedBattle, battleResult) = if (isChallenger) {
                    // Challenger made move, now wait for opponent or complete round
                    let newStatus = if (battle.status == #WaitingForChallengerMove) {
                        #WaitingForOpponentMove
                    } else { #InProgress };
                    
                    let updated = {
                        battle with
                        status = newStatus;
                        lastMoveAt = Time.now();
                    };
                    
                    if (newStatus == #WaitingForOpponentMove) {
                        (updated, null)
                    } else {
                        // Both moves made, process round
                        processNPCBattleRound(updated, move)
                    }
                } else {
                    // Opponent made move, complete the round
                    processPlayerBattleRound(battle, move)
                };
                
                battles.put(battleId, updatedBattle);
                
                switch (battleResult) {
                    case (?result) { #ok(result) };
                    case null { #err("Move recorded, waiting for opponent") };
                }
            };
            case null { #err("Battle not found") };
        };
    };
    
    private func processPlayerBattleRound(battle: Battle, opponentMove: BattleMove) : (Battle, ?BattleResult) {
        // For now, simulate challenger move (this could be stored separately)
        let challengerMove = simulateMove(battle.challengerPetId);
        let opponentPetId = battle.opponentPetId;
        
        switch (pets.get(battle.challengerPetId), pets.get(opponentPetId)) {
            case (?challengerPet, ?opponentPet) {
                let (challengerDamage, opponentDamage, roundResult) = calculateBattleDamage(challengerMove, opponentMove, challengerPet, opponentPet);
                
                let newChallengerHealth = if (challengerDamage < 0) {
                    Int.abs(Int.max(0, Int.abs(challengerDamage) - battle.challengerHealth))
                } else {
                    battle.challengerHealth
                };
                
                let newOpponentHealth = if (opponentDamage < 0) {
                    Int.abs(Int.max(0, Int.abs(opponentDamage) - battle.opponentHealth))
                } else {
                    battle.opponentHealth
                };
                
                let round: BattleRound = {
                    playerMove = challengerMove;
                    opponentMove = opponentMove;
                    playerDamage = challengerDamage;
                    opponentDamage = opponentDamage;
                    roundResult = roundResult;
                };
                
                let newRounds = Array.append(battle.rounds, [round]);
                let newCurrentRound = battle.currentRound + 1;
                
                // Check if battle is over
                if (newChallengerHealth == 0 or newOpponentHealth == 0 or newCurrentRound >= MAX_BATTLE_ROUNDS) {
                    let winner = if (newChallengerHealth > newOpponentHealth) battle.challenger else battle.opponent;
                    
                    let completedBattle = {
                        battle with
                        status = #Completed;
                        rounds = newRounds;
                        currentRound = newCurrentRound;
                        challengerHealth = newChallengerHealth;
                        opponentHealth = newOpponentHealth;
                    };
                    
                    let battleResult = completeBattle(completedBattle, winner);
                    (completedBattle, ?battleResult)
                } else {
                    let updatedBattle = {
                        battle with
                        status = #WaitingForChallengerMove;
                        rounds = newRounds;
                        currentRound = newCurrentRound;
                        challengerHealth = newChallengerHealth;
                        opponentHealth = newOpponentHealth;
                        lastMoveAt = Time.now();
                    };
                    (updatedBattle, null)
                }
            };
            case (_, _) {
                let errorBattle = { battle with status = #Cancelled };
                let errorResult: BattleResult = {
                    winner = battle.challenger; // Default winner
                    rounds = [];
                    playerFinalHealth = 0;
                    opponentFinalHealth = 0;
                    experienceGained = 0;
                    mysteryBoxesWon = [];
                    battleReward = 0;
                };
                (errorBattle, ?errorResult)
            };
        }
    };
    
    private func processNPCBattleRound(battle: Battle, challengerMove: BattleMove) : (Battle, ?BattleResult) {
        // Simulate NPC opponent move
        let opponentMove = simulateMove(battle.opponentPetId);
        
        switch (pets.get(battle.challengerPetId), pets.get(battle.opponentPetId)) {
            case (?challengerPet, ?opponentPet) {
                let (challengerDamage, opponentDamage, roundResult) = calculateBattleDamage(challengerMove, opponentMove, challengerPet, opponentPet);
                
                let newChallengerHealth = if (challengerDamage < 0) {
                    Int.abs(Int.max(0, Int.abs(challengerDamage) - battle.challengerHealth))
                } else {
                    battle.challengerHealth
                };
                
                let newOpponentHealth = if (opponentDamage < 0) {
                    Int.abs(Int.max(0, Int.abs(opponentDamage) - battle.opponentHealth))
                } else {
                    battle.opponentHealth
                };
                
                let round: BattleRound = {
                    playerMove = challengerMove;
                    opponentMove = opponentMove;
                    playerDamage = challengerDamage;
                    opponentDamage = opponentDamage;
                    roundResult = roundResult;
                };
                
                let newRounds = Array.append(battle.rounds, [round]);
                let newCurrentRound = battle.currentRound + 1;
                
                // Check if battle is over
                if (newChallengerHealth == 0 or newOpponentHealth == 0 or newCurrentRound >= MAX_BATTLE_ROUNDS) {
                    let winner = if (newChallengerHealth > newOpponentHealth) battle.challenger else battle.opponent;
                    
                    let completedBattle = {
                        battle with
                        status = #Completed;
                        rounds = newRounds;
                        currentRound = newCurrentRound;
                        challengerHealth = newChallengerHealth;
                        opponentHealth = newOpponentHealth;
                    };
                    
                    let battleResult = completeBattle(completedBattle, winner);
                    (completedBattle, ?battleResult)
                } else {
                    let updatedBattle = {
                        battle with
                        status = #WaitingForChallengerMove;
                        rounds = newRounds;
                        currentRound = newCurrentRound;
                        challengerHealth = newChallengerHealth;
                        opponentHealth = newOpponentHealth;
                        lastMoveAt = Time.now();
                    };
                    (updatedBattle, null)
                }
            };
            case (_, _) {
                let errorBattle = { battle with status = #Cancelled };
                let errorResult: BattleResult = {
                    winner = battle.challenger;
                    rounds = [];
                    playerFinalHealth = 0;
                    opponentFinalHealth = 0;
                    experienceGained = 0;
                    mysteryBoxesWon = [];
                    battleReward = 0;
                };
                (errorBattle, ?errorResult)
            };
        }
    };
    
    private func simulateMove(petId: Nat) : BattleMove {
        let seed = Int.abs(Time.now() + petId) % 3;
        switch (seed) {
            case (0) { #Attack };
            case (1) { #Defend };
            case (_) { #Special };
        }
    };
    
    private func calculateBattleDamage(move1: BattleMove, move2: BattleMove, pet1: Pet, pet2: Pet) : (Int, Int, Text) {
        let baseDamage1 = pet1.attack;
        let baseDamage2 = pet2.attack;
        let defense1 = pet1.defense;
        let defense2 = pet2.defense;
        
        // Strategic combat system:
        // Attack > Special > Defend > Attack (rock-paper-scissors)
        let (damage1, damage2, result) = switch (move1, move2) {
            case (#Attack, #Attack) {
                // Both attack - normal damage
                (0 - (baseDamage1 - defense2 / 2), 0 - (baseDamage2 - defense1 / 2), "Both pets attacked fiercely!")
            };
            case (#Attack, #Defend) {
                // Attack vs Defend - defender takes less damage but still gets hit
                (0 - ((baseDamage1 - defense2) / 3), 0, "Attacker's damage was reduced by defender's guard!")
            };
            case (#Attack, #Special) {
                // Attack vs Special - attacker wins, special fails
                (0, 0 - (baseDamage1 + 5), "Attack interrupted the special move!")
            };
            case (#Defend, #Attack) {
                // Defend vs Attack - defender takes less damage
                (0, 0 - ((baseDamage2 - defense1) / 3), "Defender reduced incoming damage!")
            };
            case (#Defend, #Defend) {
                // Both defend - no damage, but restore some energy
                (0, 0, "Both pets defended and recovered energy!")
            };
            case (#Defend, #Special) {
                // Defend vs Special - special breaks through defense
                (0 - (baseDamage2 * 2 - defense1), 0, "Special move broke through the defense!")
            };
            case (#Special, #Attack) {
                // Special vs Attack - special gets interrupted
                (0 - (baseDamage2 + 5), 0, "Special move was interrupted by attack!")
            };
            case (#Special, #Defend) {
                // Special vs Defend - special breaks defense
                (0, 0 - (baseDamage1 * 2 - defense2), "Special move shattered the defense!")
            };
            case (#Special, #Special) {
                // Both special - big damage to both
                (0 - (baseDamage1 * 2), 0 - (baseDamage2 * 2), "Both pets unleashed devastating special attacks!")
            };
        };
        
        // Ensure minimum damage of 1 when an attack lands
        let finalDamage1 = if (damage1 < 0) Int.min(-1, damage1) else damage1;
        let finalDamage2 = if (damage2 < 0) Int.min(-1, damage2) else damage2;
        
        (finalDamage1, finalDamage2, result)
    };
    
    private func completeBattle(battle: Battle, winner: Principal) : BattleResult {
        let isWinner = winner == battle.challenger;
        let winnerPetId = if (isWinner) battle.challengerPetId else battle.opponentPetId;
        let loserPetId = if (isWinner) battle.opponentPetId else battle.challengerPetId;
        
        // Generate random rewards for winner
        let (experienceGained, mysteryBoxes, battleReward, resources) = generateBattleRewards(isWinner);
        
        // Update winner's pet with experience
        switch (pets.get(winnerPetId)) {
            case (?winnerPet) {
                let updatedPet = {
                    winnerPet with
                    experience = winnerPet.experience + experienceGained;
                    energy = winnerPet.energy - 30; // Battle energy cost
                };
                pets.put(winnerPetId, updatedPet);
            };
            case null {};
        };
        
        // Update loser's pet (reduce energy)
        switch (pets.get(loserPetId)) {
            case (?loserPet) {
                let updatedPet = {
                    loserPet with
                    energy = loserPet.energy - 30;
                    health = if (loserPet.health > 10) loserPet.health - 10 else 1; // Minor health penalty
                };
                pets.put(loserPetId, updatedPet);
            };
            case null {};
        };
        
        // Add rewards to winner's inventory
        switch (players.get(winner)) {
            case (?winnerPlayer) {
                var updatedPlayer = {
                    winnerPlayer with
                    icpBalance = winnerPlayer.icpBalance + battleReward;
                    lastActive = Time.now();
                };
                
                // Add mystery boxes
                for (boxTier in mysteryBoxes.vals()) {
                    let mysteryBox: MysteryBox = {
                        id = nextMysteryBoxId;
                        tier = boxTier;
                        owner = winner;
                        obtainedAt = Time.now();
                        isOpened = false;
                    };
                    mysteryBoxes.put(nextMysteryBoxId, mysteryBox);
                    nextMysteryBoxId += 1;
                    
                    updatedPlayer := {
                        updatedPlayer with
                        mysteryBoxes = Array.append(updatedPlayer.mysteryBoxes, [mysteryBox.id]);
                    };
                };
                
                // Add resources
                var newResources: [Nat] = [];
                for (resource in resources.vals()) {
                    resources.put(resource.id, resource);
                    newResources := Array.append(newResources, [resource.id]);
                };
                
                updatedPlayer := {
                    updatedPlayer with
                    resources = Array.append(updatedPlayer.resources, newResources);
                };
                
                players.put(winner, updatedPlayer);
            };
            case null {};
        };
        
        {
            winner = winner;
            rounds = battle.rounds;
            playerFinalHealth = battle.challengerHealth;
            opponentFinalHealth = battle.opponentHealth;
            experienceGained = experienceGained;
            mysteryBoxesWon = mysteryBoxes;
            battleReward = battleReward;
        }
    };
    
    private func generateBattleRewards(isWinner: Bool) : (Nat, [MysteryBoxTier], Nat, [Resource]) {
        let seed = Int.abs(Time.now());
        
        if (not isWinner) {
            // Losers get minimal rewards
            return (5, [], 1000000, []); // 5 XP, 0.01 ICP
        };
        
        // Winners get random rewards
        let baseExperience = 25 + (seed % 25); // 25-50 XP
        let icpReward = 5000000 + Nat.fromInt(seed % 10000000); // 0.05-0.15 ICP
        
        var mysteryBoxes: [MysteryBoxTier] = [];
        var battleResources: [Resource] = [];
        
        // 60% chance for mystery box
        if (seed % 100 < 60) {
            let boxTier = generateMysteryBoxTier();
            mysteryBoxes := [boxTier];
        };
        
        // 40% chance for bonus resources
        if ((seed / 10) % 100 < 40) {
            let resourceType = switch ((seed / 100) % 4) {
                case (0) #Food(#PremiumFood);
                case (1) #Material(#Stone);
                case (2) #Potion(#HealthPotion);
                case (_) #Material(#Wood);
            };
            let resource = createRandomResource(resourceType);
            battleResources := [resource];
        };
        
        // 20% chance for extra XP
        let bonusXP = if ((seed / 1000) % 100 < 20) { 25 } else { 0 };
        
        (baseExperience + bonusXP, mysteryBoxes, icpReward, battleResources)
    };
    
    // ===== FEL PACKAGE PURCHASE SYSTEM =====
    
    public func purchaseFELPackage(packageId: Nat) : async Result.Result<Text, Text> {
        switch (felPackagesMap.get(packageId), stashes.get(msg.caller)) {
            case (?package, ?stash) {
                if (not package.isActive) {
                    return #err("Package is no longer available");
                };
                
                if (stash.gameSessionActive) {
                    return #err("Cannot purchase FEL packages while in game session. Please sync to marketplace first.");
                };
                
                if (stash.icpBalance < package.icpPrice) {
                    return #err("Insufficient ICP balance to purchase this package");
                };
                
                // Calculate FEL tokens to receive (base + bonus)
                let bonusFEL = (package.felAmount * package.bonusPercentage) / 100;
                let totalFEL = package.felAmount + bonusFEL;
                
                // Create purchase record
                let purchase: FELPurchase = {
                    id = nextPurchaseId;
                    buyer = msg.caller;
                    packageId = packageId;
                    felReceived = totalFEL;
                    icpPaid = package.icpPrice;
                    purchasedAt = Time.now();
                    transactionHash = null; // Could be filled with actual transaction hash
                };
                
                felPurchasesMap.put(nextPurchaseId, purchase);
                nextPurchaseId += 1;
                
                // Update player stash
                let updatedStash = {
                    stash with
                    felBalance = stash.felBalance + totalFEL;
                    icpBalance = stash.icpBalance - package.icpPrice;
                };
                stashes.put(msg.caller, updatedStash);
                
                // Update treasury and statistics
                gameTreasury += package.icpPrice;
                totalFELSold += totalFEL;
                totalICPFromFELSales += package.icpPrice;
                totalFELMinted += totalFEL;
                
                #ok("Successfully purchased " # package.name # "! Received " # Nat.toText(totalFEL) # " FEL tokens (" # Nat.toText(package.felAmount) # " base + " # Nat.toText(bonusFEL) # " bonus).")
            };
            case (null, _) { #err("Package not found") };
            case (_, null) { #err("Player stash not found. Please initialize your account first.") };
        };
    };
    
    public func createFELPackage(name: Text, description: Text, felAmount: Nat, bonusPercentage: Nat, icpPrice: Nat, packageType: FELPackageType) : async Result.Result<Nat, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game owner can create FEL packages");
        };
        
        let package: FELPackage = {
            id = nextPackageId;
            name = name;
            description = description;
            felAmount = felAmount;
            bonusPercentage = bonusPercentage;
            icpPrice = icpPrice;
            isActive = true;
            packageType = packageType;
            createdAt = Time.now();
        };
        
        felPackagesMap.put(nextPackageId, package);
        nextPackageId += 1;
        
        #ok(package.id)
    };
    
    public func updateFELPackage(packageId: Nat, name: ?Text, description: ?Text, felAmount: ?Nat, bonusPercentage: ?Nat, icpPrice: ?Nat, isActive: ?Bool) : async Result.Result<Text, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game owner can update FEL packages");
        };
        
        switch (felPackagesMap.get(packageId)) {
            case (?package) {
                let updatedPackage = {
                    package with
                    name = switch (name) { case (?n) n; case null package.name };
                    description = switch (description) { case (?d) d; case null package.description };
                    felAmount = switch (felAmount) { case (?f) f; case null package.felAmount };
                    bonusPercentage = switch (bonusPercentage) { case (?b) b; case null package.bonusPercentage };
                    icpPrice = switch (icpPrice) { case (?p) p; case null package.icpPrice };
                    isActive = switch (isActive) { case (?a) a; case null package.isActive };
                };
                
                felPackagesMap.put(packageId, updatedPackage);
                #ok("Package updated successfully")
            };
            case null { #err("Package not found") };
        };
    };
    
    public func deactivateFELPackage(packageId: Nat) : async Result.Result<Text, Text> {
        if (msg.caller != gameOwner) {
            return #err("Only the game owner can deactivate FEL packages");
        };
        
        switch (felPackagesMap.get(packageId)) {
            case (?package) {
                let deactivatedPackage = { package with isActive = false };
                felPackagesMap.put(packageId, deactivatedPackage);
                #ok("Package deactivated successfully")
            };
            case null { #err("Package not found") };
        };
    };
    
    // ===== PET GANG SYSTEM =====
    
    public func createPetGang(name: Text, description: Text, petIds: [Nat], formation: GangFormation) : async Result.Result<Nat, Text> {
        switch (players.get(msg.caller)) {
            case (?player) {
                if (petIds.size() == 0 or petIds.size() > 6) {
                    return #err("Gang must have between 1 and 6 pets");
                };
                
                // Verify player owns all pets and pets are available
                for (petId in petIds.vals()) {
                    switch (pets.get(petId)) {
                        case (?pet) {
                            if (pet.owner != msg.caller) {
                                return #err("You don't own pet #" # Nat.toText(petId));
                            };
                            if (pet.health < pet.maxHealth / 2) {
                                return #err("Pet #" # Nat.toText(petId) # " is too injured for gang battles");
                            };
                            if (pet.energy < 30) {
                                return #err("Pet #" # Nat.toText(petId) # " doesn't have enough energy for gang battles");
                            };
                        };
                        case null {
                            return #err("Pet #" # Nat.toText(petId) # " not found");
                        };
                    };
                };
                
                let totalPower = calculateGangPower(petIds, formation);
                
                let gang: PetGang = {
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
                
                gangsMap.put(nextGangId, gang);
                nextGangId += 1;
                
                #ok(gang.id)
            };
            case null { #err("Player not found. Please initialize your account first.") };
        };
    };
    
    public func updateGangFormation(gangId: Nat, formation: GangFormation) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId)) {
            case (?gang) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang");
                };
                
                let totalPower = calculateGangPower(gang.members, formation);
                let updatedGang = {
                    gang with
                    formation = formation;
                    totalPower = totalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Gang formation updated successfully")
            };
            case null { #err("Gang not found") };
        };
    };
    
    public func addPetToGang(gangId: Nat, petId: Nat) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId), pets.get(petId)) {
            case (?gang, ?pet) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang");
                };
                
                if (pet.owner != msg.caller) {
                    return #err("You don't own this pet");
                };
                
                if (gang.members.size() >= 6) {
                    return #err("Gang is already at maximum capacity (6 pets)");
                };
                
                // Check if pet is already in gang
                let alreadyInGang = Array.find<Nat>(gang.members, func(id) = id == petId);
                if (alreadyInGang != null) {
                    return #err("Pet is already in this gang");
                };
                
                if (pet.health < pet.maxHealth / 2 or pet.energy < 30) {
                    return #err("Pet is not ready for battle");
                };
                
                let updatedMembers = Array.append(gang.members, [petId]);
                let totalPower = calculateGangPower(updatedMembers, gang.formation);
                
                let updatedGang = {
                    gang with
                    members = updatedMembers;
                    totalPower = totalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Pet added to gang successfully")
            };
            case (_, _) { #err("Gang or pet not found") };
        };
    };
    
    public func removePetFromGang(gangId: Nat, petId: Nat) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId)) {
            case (?gang) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang");
                };
                
                if (gang.members.size() <= 1) {
                    return #err("Cannot remove the last pet from a gang. Delete the gang instead.");
                };
                
                let updatedMembers = Array.filter<Nat>(gang.members, func(id) = id != petId);
                if (updatedMembers.size() == gang.members.size()) {
                    return #err("Pet is not in this gang");
                };
                
                let totalPower = calculateGangPower(updatedMembers, gang.formation);
                
                let updatedGang = {
                    gang with
                    members = updatedMembers;
                    totalPower = totalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Pet removed from gang successfully")
            };
            case null { #err("Gang not found") };
        };
    };
    
    public func challengeGang(opponentGangId: Nat, myGangId: Nat) : async Result.Result<Nat, Text> {
        switch (gangsMap.get(myGangId), gangsMap.get(opponentGangId)) {
            case (?challengerGang, ?opponentGang) {
                if (challengerGang.owner != msg.caller) {
                    return #err("You don't own the challenger gang");
                };
                
                if (opponentGang.owner == msg.caller) {
                    return #err("Cannot challenge your own gang");
                };
                
                // Check if all pets in both gangs are battle-ready
                let challengerReady = await validateGangBattleReadiness(challengerGang.members);
                let opponentReady = await validateGangBattleReadiness(opponentGang.members);
                
                if (not challengerReady) {
                    return #err("Some pets in your gang are not ready for battle");
                };
                
                if (not opponentReady) {
                    return #err("Some pets in the opponent gang are not ready for battle");
                };
                
                let gangBattle: GangBattle = {
                    id = nextGangBattleId;
                    challenger = msg.caller;
                    opponent = opponentGang.owner;
                    challengerGangId = myGangId;
                    opponentGangId = opponentGangId;
                    battleRounds = [];
                    status = #InProgress;
                    winner = null;
                    createdAt = Time.now();
                    completedAt = null;
                };
                
                gangBattlesMap.put(nextGangBattleId, gangBattle);
                
                // Start automatic gang battle
                let battleResult = await executeGangBattle(nextGangBattleId);
                nextGangBattleId += 1;
                
                switch (battleResult) {
                    case (#ok(_)) { #ok(gangBattle.id) };
                    case (#err(error)) { #err(error) };
                }
            };
            case (_, _) { #err("One or both gangs not found") };
        };
    };
    
    private func calculateGangPower(petIds: [Nat], formation: GangFormation) : Nat {
        var totalPower: Nat = 0;
        
        for (petId in petIds.vals()) {
            switch (pets.get(petId)) {
                case (?pet) {
                    let basePower = pet.attack + pet.defense + pet.maxHealth + pet.maxEnergy;
                    let formationBonus = switch (formation) {
                        case (#Offensive) { (pet.attack * 110) / 100 }; // +10% attack
                        case (#Defensive) { (pet.defense * 110) / 100 }; // +10% defense
                        case (#Balanced) { (basePower * 105) / 100 };   // +5% all stats
                        case (#Swift) { (pet.maxEnergy * 115) / 100 };  // +15% energy
                    };
                    totalPower += basePower + formationBonus;
                };
                case null {};
            };
        };
        
        totalPower
    };
    
    private func validateGangBattleReadiness(petIds: [Nat]) : async Bool {
        for (petId in petIds.vals()) {
            switch (pets.get(petId)) {
                case (?pet) {
                    if (pet.health < pet.maxHealth / 2 or pet.energy < 30) {
                        return false;
                    };
                };
                case null { return false };
            };
        };
        true
    };
    
    private func executeGangBattle(battleId: Nat) : async Result.Result<GangBattleResult, Text> {
        switch (gangBattlesMap.get(battleId)) {
            case (?battle) {
                switch (gangsMap.get(battle.challengerGangId), gangsMap.get(battle.opponentGangId)) {
                    case (?challengerGang, ?opponentGang) {
                        var battleRounds: [GangBattleRound] = [];
                        var challengerWins: Nat = 0;
                        var opponentWins: Nat = 0;
                        var roundNumber: Nat = 1;
                        
                        let maxRounds = Nat.min(challengerGang.members.size(), opponentGang.members.size());
                        
                        // Fight each pet 1v1 until one gang is defeated
                        for (i in Iter.range(0, maxRounds - 1)) {
                            let challengerPetId = challengerGang.members[i];
                            let opponentPetId = opponentGang.members[i];
                            
                            switch (pets.get(challengerPetId), pets.get(opponentPetId)) {
                                case (?challengerPet, ?opponentPet) {
                                    // Simulate round with formation bonuses
                                    let challengerMove = simulateMove(challengerPetId);
                                    let opponentMove = simulateMove(opponentPetId);
                                    
                                    let enhancedChallengerPet = applyFormationBonus(challengerPet, challengerGang.formation);
                                    let enhancedOpponentPet = applyFormationBonus(opponentPet, opponentGang.formation);
                                    
                                    let (challengerDamage, opponentDamage, description) = calculateBattleDamage(
                                        challengerMove, opponentMove, 
                                        enhancedChallengerPet, enhancedOpponentPet
                                    );
                                    
                                    let roundWinner = if (Int.abs(challengerDamage) > Int.abs(opponentDamage)) {
                                        challengerWins += 1;
                                        ?challengerPetId
                                    } else {
                                        opponentWins += 1;
                                        ?opponentPetId
                                    };
                                    
                                    let round: GangBattleRound = {
                                        roundNumber = roundNumber;
                                        challengerPetId = challengerPetId;
                                        opponentPetId = opponentPetId;
                                        challengerMove = challengerMove;
                                        opponentMove = opponentMove;
                                        challengerDamage = challengerDamage;
                                        opponentDamage = opponentDamage;
                                        winner = roundWinner;
                                        description = description;
                                    };
                                    
                                    battleRounds := Array.append(battleRounds, [round]);
                                    roundNumber += 1;
                                };
                                case (_, _) {};
                            };
                        };
                        
                        // Determine gang battle winner
                        let gangWinner = if (challengerWins > opponentWins) {
                            battle.challenger
                        } else {
                            battle.opponent
                        };
                        
                        // Update gang battle record
                        let completedBattle = {
                            battle with
                            battleRounds = battleRounds;
                            status = #Completed;
                            winner = ?gangWinner;
                            completedAt = ?Time.now();
                        };
                        gangBattlesMap.put(battleId, completedBattle);
                        
                        // Update gang statistics
                        let updatedChallengerGang = {
                            challengerGang with
                            lastBattle = Time.now();
                            wins = if (gangWinner == battle.challenger) challengerGang.wins + 1 else challengerGang.wins;
                            losses = if (gangWinner != battle.challenger) challengerGang.losses + 1 else challengerGang.losses;
                        };
                        
                        let updatedOpponentGang = {
                            opponentGang with
                            lastBattle = Time.now();
                            wins = if (gangWinner == battle.opponent) opponentGang.wins + 1 else opponentGang.wins;
                            losses = if (gangWinner != battle.opponent) opponentGang.losses + 1 else opponentGang.losses;
                        };
                        
                        gangsMap.put(battle.challengerGangId, updatedChallengerGang);
                        gangsMap.put(battle.opponentGangId, updatedOpponentGang);
                        
                        // Generate rewards
                        let (experienceGained, mysteryBoxes, felReward) = generateGangBattleRewards(gangWinner == battle.challenger, challengerGang.members.size() + opponentGang.members.size());
                        
                        // Apply rewards to all pets in winning gang
                        let winningGang = if (gangWinner == battle.challenger) challengerGang else opponentGang;
                        for (petId in winningGang.members.vals()) {
                            switch (pets.get(petId)) {
                                case (?pet) {
                                    let updatedPet = {
                                        pet with
                                        experience = pet.experience + 20; // Gang battle XP bonus
                                        energy = if (pet.energy >= 30) pet.energy - 30 else 0;
                                    };
                                    pets.put(petId, updatedPet);
                                };
                                case null {};
                            };
                        };
                        
                        let result: GangBattleResult = {
                            winner = gangWinner;
                            totalRounds = battleRounds.size();
                            challengerWins = challengerWins;
                            opponentWins = opponentWins;
                            experienceGained = experienceGained;
                            mysteryBoxesWon = mysteryBoxes;
                            felReward = felReward;
                        };
                        
                        #ok(result)
                    };
                    case (_, _) { #err("Gangs not found") };
                }
            };
            case null { #err("Battle not found") };
        };
    };
    
    private func applyFormationBonus(pet: Pet, formation: GangFormation) : Pet {
        switch (formation) {
            case (#Offensive) {
                { pet with attack = (pet.attack * 110) / 100 } // +10% attack
            };
            case (#Defensive) {
                { pet with defense = (pet.defense * 110) / 100 } // +10% defense
            };
            case (#Balanced) {
                {
                    pet with 
                    attack = (pet.attack * 105) / 100;
                    defense = (pet.defense * 105) / 100;
                    maxHealth = (pet.maxHealth * 105) / 100;
                } // +5% all stats
            };
            case (#Swift) {
                { pet with maxEnergy = (pet.maxEnergy * 115) / 100 } // +15% energy
            };
        }
    };
    
    private func generateGangBattleRewards(isWinner: Bool, totalPets: Nat) : ([( Nat, Nat)], [MysteryBoxTier], Nat) {
        let baseXP = if (isWinner) 30 else 10;
        let felReward = if (isWinner) (totalPets * 10) else (totalPets * 3);
        
        let seed = Int.abs(Time.now());
        var mysteryBoxes: [MysteryBoxTier] = [];
        
        // Winners get better mystery box chances
        if (isWinner) {
            if (seed % 100 < 40) { // 40% chance for winner
                let boxTier = generateMysteryBoxTier();
                mysteryBoxes := [boxTier];
            };
        } else {
            if (seed % 100 < 15) { // 15% chance for loser
                mysteryBoxes := [#Common];
            };
        };
        
        ([], mysteryBoxes, felReward)
    };
    
    // ===== MARKETPLACE & SYNC SYSTEM =====
    
    // Sync Functions - Core of the marketplace integration
    public func syncFromMarketplace() : async Result.Result<PlayerStash, Text> {
        switch (stashes.get(msg.caller)) {
            case (?stash) {
                if (stash.gameSessionActive) {
                    return #err("Game session already active. Please sync to marketplace first.");
                };
                
                // Load player's marketplace assets into game session
                let gamePlayer: Player = {
                    principal = msg.caller;
                    pets = Array.map<Pet, Nat>(stash.pets, func(pet) = pet.id);
                    resources = Array.map<Resource, Nat>(stash.resources, func(resource) = resource.id);
                    mysteryBoxes = [];
                    wearableItems = Array.map<WearableItem, Nat>(stash.wearableItems, func(item) = item.id);
                    icpBalance = stash.icpBalance;
                    level = 1;
                    experience = 0;
                    explorationEnergy = MAX_EXPLORATION_ENERGY;
                    maxExplorationEnergy = MAX_EXPLORATION_ENERGY;
                    discoveredAreas = [1];
                    createdAt = Time.now();
                    lastActive = Time.now();
                    lastEnergyRestore = Time.now();
                };
                
                players.put(msg.caller, gamePlayer);
                
                // Load assets into game storage
                for (pet in stash.pets.vals()) {
                    pets.put(pet.id, pet);
                };
                for (item in stash.wearableItems.vals()) {
                    wearableItems.put(item.id, item);
                };
                for (resource in stash.resources.vals()) {
                    resources.put(resource.id, resource);
                };
                
                // Mark session as active
                let updatedStash = {
                    stash with
                    gameSessionActive = true;
                    lastSyncTime = Time.now();
                };
                stashes.put(msg.caller, updatedStash);
                
                #ok(updatedStash)
            };
            case null {
                // Create new player stash
                let newStash: PlayerStash = {
                    owner = msg.caller;
                    pets = [];
                    wearableItems = [];
                    resources = [];
                    icpBalance = 50000000; // Starting ICP balance
                    felBalance = 100; // Starting FEL tokens
                    felTokens = [];
                    lastSyncTime = Time.now();
                    gameSessionActive = true;
                };
                stashes.put(msg.caller, newStash);
                
                // Initialize game player
                let _ = await initializePlayer();
                
                #ok(newStash)
            };
        };
    };
    
    public func syncToMarketplace() : async Result.Result<SyncData, Text> {
        switch (stashes.get(msg.caller), players.get(msg.caller)) {
            case (?stash, ?gamePlayer) {
                if (not stash.gameSessionActive) {
                    return #err("No active game session to sync");
                };
                
                // Collect updated and new assets
                var petsUpdated: [Pet] = [];
                var newPets: [Pet] = [];
                var newWearables: [WearableItem] = [];
                var newResources: [Resource] = [];
                
                // Get current pets and check for updates/new ones
                for (petId in gamePlayer.pets.vals()) {
                    switch (pets.get(petId)) {
                        case (?pet) {
                            // Check if pet existed before session
                            let wasExisting = Array.find<Pet>(stash.pets, func(p) = p.id == petId);
                            switch (wasExisting) {
                                case (?_) { petsUpdated := Array.append(petsUpdated, [pet]) };
                                case null { newPets := Array.append(newPets, [pet]) };
                            };
                        };
                        case null {};
                    };
                };
                
                // Get new wearables
                for (itemId in gamePlayer.wearableItems.vals()) {
                    switch (wearableItems.get(itemId)) {
                        case (?item) {
                            let wasExisting = Array.find<WearableItem>(stash.wearableItems, func(i) = i.id == itemId);
                            if (wasExisting == null) {
                                newWearables := Array.append(newWearables, [item]);
                            };
                        };
                        case null {};
                    };
                };
                
                // Get new resources
                for (resourceId in gamePlayer.resources.vals()) {
                    switch (resources.get(resourceId)) {
                        case (?resource) {
                            let wasExisting = Array.find<Resource>(stash.resources, func(r) = r.id == resourceId);
                            if (wasExisting == null) {
                                newResources := Array.append(newResources, [resource]);
                            };
                        };
                        case null {};
                    };
                };
                
                // Calculate ICP balance change
                let icpBalanceChange = Int.abs(gamePlayer.icpBalance) - Int.abs(stash.icpBalance);
                
                // Update stash with all assets
                let allCurrentPets = Array.mapFilter<Nat, Pet>(gamePlayer.pets, func(id) { pets.get(id) });
                let allCurrentItems = Array.mapFilter<Nat, WearableItem>(gamePlayer.wearableItems, func(id) { wearableItems.get(id) });
                let allCurrentResources = Array.mapFilter<Nat, Resource>(gamePlayer.resources, func(id) { resources.get(id) });
                
                let updatedStash: PlayerStash = {
                    stash with
                    pets = allCurrentPets;
                    wearableItems = allCurrentItems;
                    resources = allCurrentResources;
                    icpBalance = gamePlayer.icpBalance;
                    lastSyncTime = Time.now();
                    gameSessionActive = false;
                };
                stashes.put(msg.caller, updatedStash);
                
                // Clear game session data
                players.delete(msg.caller);
                
                let syncData: SyncData = {
                    petsUpdated = petsUpdated;
                    newPets = newPets;
                    newWearables = newWearables;
                    newResources = newResources;
                    icpBalanceChange = icpBalanceChange;
                    experienceGained = gamePlayer.experience;
                };
                
                #ok(syncData)
            };
            case (_, _) { #err("No active game session or stash found") };
        };
    };
    
    // Marketplace Functions
    public func listAssetForSale(asset: MarketplaceAsset, price: Nat) : async Result.Result<Nat, Text> {
        switch (stashes.get(msg.caller)) {
            case (?stash) {
                if (stash.gameSessionActive) {
                    return #err("Cannot list assets while in game session. Please sync to marketplace first.");
                };
                
                // Verify ownership and remove from stash
                let (updatedStash, category) = switch (asset) {
                    case (#Pet(pet)) {
                        if (pet.owner != msg.caller) {
                            return #err("You don't own this pet");
                        };
                        let filteredPets = Array.filter<Pet>(stash.pets, func(p) = p.id != pet.id);
                        ({ stash with pets = filteredPets }, #Pets)
                    };
                    case (#WearableItem(item)) {
                        if (item.owner != msg.caller) {
                            return #err("You don't own this item");
                        };
                        let filteredItems = Array.filter<WearableItem>(stash.wearableItems, func(i) = i.id != item.id);
                        ({ stash with wearableItems = filteredItems }, #Wearables)
                    };
                    case (#Resource(resource)) {
                        let filteredResources = Array.filter<Resource>(stash.resources, func(r) = r.id != resource.id);
                        ({ stash with resources = filteredResources }, #Resources)
                    };
                };
                
                let listing: MarketplaceListing = {
                    id = nextListingId;
                    seller = msg.caller;
                    asset = asset;
                    price = price;
                    listedAt = Time.now();
                    isActive = true;
                    category = category;
                };
                
                listings.put(nextListingId, listing);
                stashes.put(msg.caller, updatedStash);
                nextListingId += 1;
                
                #ok(listing.id)
            };
            case null { #err("Player stash not found") };
        };
    };
    
    public func purchaseAsset(listingId: Nat) : async Result.Result<Text, Text> {
        switch (listings.get(listingId), stashes.get(msg.caller)) {
            case (?listing, ?buyerStash) {
                if (not listing.isActive) {
                    return #err("Listing is no longer active");
                };
                
                if (buyerStash.gameSessionActive) {
                    return #err("Cannot purchase while in game session. Please sync to marketplace first.");
                };
                
                if (listing.seller == msg.caller) {
                    return #err("Cannot buy your own listing");
                };
                
                let totalCost = listing.price + calculateTreasuryCommission(listing.price);
                if (buyerStash.icpBalance < totalCost) {
                    return #err("Insufficient ICP balance");
                };
                
                // Process purchase
                let _ = collectTreasuryCommission(listing.price);
                
                // Update buyer stash
                let updatedBuyerStash = switch (listing.asset) {
                    case (#Pet(pet)) {
                        let updatedPet = { pet with owner = msg.caller };
                        {
                            buyerStash with
                            pets = Array.append(buyerStash.pets, [updatedPet]);
                            icpBalance = buyerStash.icpBalance - totalCost;
                        }
                    };
                    case (#WearableItem(item)) {
                        let updatedItem = { item with owner = msg.caller };
                        {
                            buyerStash with
                            wearableItems = Array.append(buyerStash.wearableItems, [updatedItem]);
                            icpBalance = buyerStash.icpBalance - totalCost;
                        }
                    };
                    case (#Resource(resource)) {
                        {
                            buyerStash with
                            resources = Array.append(buyerStash.resources, [resource]);
                            icpBalance = buyerStash.icpBalance - totalCost;
                        }
                    };
                };
                
                // Update seller stash
                switch (stashes.get(listing.seller)) {
                    case (?sellerStash) {
                        let updatedSellerStash = {
                            sellerStash with
                            icpBalance = sellerStash.icpBalance + listing.price;
                        };
                        stashes.put(listing.seller, updatedSellerStash);
                    };
                    case null {};
                };
                
                // Deactivate listing
                let updatedListing = { listing with isActive = false };
                listings.put(listingId, updatedListing);
                stashes.put(msg.caller, updatedBuyerStash);
                
                #ok("Asset purchased successfully!")
            };
            case (_, _) { #err("Listing or buyer stash not found") };
        };
    };
    
    public func cancelListing(listingId: Nat) : async Result.Result<Text, Text> {
        switch (listings.get(listingId), stashes.get(msg.caller)) {
            case (?listing, ?stash) {
                if (listing.seller != msg.caller) {
                    return #err("You can only cancel your own listings");
                };
                
                if (not listing.isActive) {
                    return #err("Listing is already inactive");
                };
                
                if (stash.gameSessionActive) {
                    return #err("Cannot cancel listing while in game session. Please sync to marketplace first.");
                };
                
                // Return asset to seller stash
                let updatedStash = switch (listing.asset) {
                    case (#Pet(pet)) {
                        { stash with pets = Array.append(stash.pets, [pet]) }
                    };
                    case (#WearableItem(item)) {
                        { stash with wearableItems = Array.append(stash.wearableItems, [item]) }
                    };
                    case (#Resource(resource)) {
                        { stash with resources = Array.append(stash.resources, [resource]) }
                    };
                };
                
                let cancelledListing = { listing with isActive = false };
                listings.put(listingId, cancelledListing);
                stashes.put(msg.caller, updatedStash);
                
                #ok("Listing cancelled successfully!")
            };
            case (_, _) { #err("Listing or stash not found") };
        };
    };
    
    // Query functions
    public query func getPlayer() : async ?Player {
        switch (players.get(msg.caller)) {
            case (?player) { ?restorePlayerEnergy(player) };
            case null { null };
        }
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
    
    public query func getPlayerResources() : async [Resource] {
        switch (players.get(msg.caller)) {
            case (?player) {
                Array.mapFilter<Nat, Resource>(player.resources, func(resourceId: Nat) {
                    resources.get(resourceId)
                })
            };
            case null { [] };
        }
    };
    
    public query func getAvailableAreas() : async [ExplorationArea] {
        switch (players.get(msg.caller)) {
            case (?player) {
                let restoredPlayer = restorePlayerEnergy(player);
                Array.mapFilter<Nat, ExplorationArea>(restoredPlayer.discoveredAreas, func(areaId: Nat) {
                    explorationAreas.get(areaId)
                })
            };
            case null { [] };
        }
    };
    
    public query func getMysteryBoxes() : async [MysteryBox] {
        switch (players.get(msg.caller)) {
            case (?player) {
                Array.mapFilter<Nat, MysteryBox>(player.mysteryBoxes, func(boxId: Nat) {
                    mysteryBoxes.get(boxId)
                })
            };
            case null { [] };
        }
    };
    
    public query func getActiveBattles() : async [Battle] {
        let allBattles = Iter.toArray(battles.entries());
        Array.mapFilter<(Nat, Battle), Battle>(allBattles, func((_, battle)) {
            if (battle.challenger == msg.caller or battle.opponent == msg.caller) {
                switch (battle.status) {
                    case (#WaitingForOpponent or #WaitingForChallengerMove or #WaitingForOpponentMove or #InProgress) {
                        ?battle
                    };
                    case (_) { null };
                }
            } else { null }
        })
    };
    
    public query func getBattleHistory() : async [Battle] {
        let allBattles = Iter.toArray(battles.entries());
        Array.mapFilter<(Nat, Battle), Battle>(allBattles, func((_, battle)) {
            if (battle.challenger == msg.caller or battle.opponent == msg.caller) {
                switch (battle.status) {
                    case (#Completed) { ?battle };
                    case (_) { null };
                }
            } else { null }
        })
    };
    
    public query func getBattle(battleId: Nat) : async ?Battle {
        switch (battles.get(battleId)) {
            case (?battle) {
                if (battle.challenger == msg.caller or battle.opponent == msg.caller) {
                    ?battle
                } else { null }
            };
            case null { null };
        }
    };
    
    // Marketplace Query Functions
    public query func getMarketplaceListings(category: ?AssetCategory) : async [MarketplaceListing] {
        let allListings = Iter.toArray(listings.entries());
        Array.mapFilter<(Nat, MarketplaceListing), MarketplaceListing>(allListings, func((_, listing)) {
            if (listing.isActive) {
                switch (category) {
                    case (?cat) {
                        if (listing.category == cat) { ?listing } else { null }
                    };
                    case null { ?listing };
                }
            } else { null }
        })
    };
    
    public query func getPlayerStash() : async ?PlayerStash {
        stashes.get(msg.caller)
    };
    
    public query func getMyListings() : async [MarketplaceListing] {
        let allListings = Iter.toArray(listings.entries());
        Array.mapFilter<(Nat, MarketplaceListing), MarketplaceListing>(allListings, func((_, listing)) {
            if (listing.seller == msg.caller and listing.isActive) {
                ?listing
            } else { null }
        })
    };
    
    public query func getListing(listingId: Nat) : async ?MarketplaceListing {
        listings.get(listingId)
    };
    
    public query func generatePetNFTMetadata(petId: Nat) : async ?NFTMetadata {
        switch (stashes.get(msg.caller)) {
            case (?stash) {
                let pet = Array.find<Pet>(stash.pets, func(p) = p.id == petId);
                switch (pet) {
                    case (?foundPet) {
                        if (foundPet.owner == msg.caller) {
                            ?generateNFTMetadata(foundPet)
                        } else { null }
                    };
                    case null { null };
                }
            };
            case null { null };
        }
    };
    
    
    // FEL Token Query Functions
    public query func getFELToken(tokenId: Nat) : async ?FELToken {
        switch (felTokensMap.get(tokenId)) {
            case (?token) {
                if (token.owner == msg.caller) { ?token } else { null }
            };
            case null { null };
        }
    };
    
    public query func getPlayerFELTokens() : async [FELToken] {
        switch (stashes.get(msg.caller)) {
            case (?stash) {
                Array.mapFilter<Nat, FELToken>(stash.felTokens, func(tokenId) {
                    felTokensMap.get(tokenId)
                })
            };
            case null { [] };
        }
    };
    
    public query func getMintRequests() : async [MintRequest] {
        let allRequests = Iter.toArray(mintRequestsMap.entries());
        Array.mapFilter<(Nat, MintRequest), MintRequest>(allRequests, func((_, request)) {
            if (request.requester == msg.caller) { ?request } else { null }
        })
    };
    
    public query func getPendingMintRequests() : async [MintRequest] {
        if (msg.caller != gameOwner) { return [] };
        
        let allRequests = Iter.toArray(mintRequestsMap.entries());
        Array.mapFilter<(Nat, MintRequest), MintRequest>(allRequests, func((_, request)) {
            if (request.status == #Pending) { ?request } else { null }
        })
    };
    
    // FEL Package Query Functions
    public query func getAvailableFELPackages() : async [FELPackage] {
        let allPackages = Iter.toArray(felPackagesMap.entries());
        Array.mapFilter<(Nat, FELPackage), FELPackage>(allPackages, func((_, package)) {
            if (package.isActive) { ?package } else { null }
        })
    };
    
    public query func getFELPackage(packageId: Nat) : async ?FELPackage {
        felPackagesMap.get(packageId)
    };
    
    public query func getMyFELPurchases() : async [FELPurchase] {
        let allPurchases = Iter.toArray(felPurchasesMap.entries());
        Array.mapFilter<(Nat, FELPurchase), FELPurchase>(allPurchases, func((_, purchase)) {
            if (purchase.buyer == msg.caller) { ?purchase } else { null }
        })
    };
    
    public query func getTreasuryStats() : async TreasuryStats {
        {
            totalFELMinted = totalFELMinted;
            totalPetsMinted = totalPetsMinted;
            totalItemsMinted = totalItemsMinted;
            totalResourcesMinted = totalResourcesMinted;
            treasuryBalance = gameTreasury;
            totalCommissionsCollected = totalCommissionsCollected;
        }
    };
    
    public query func getFELSalesStats() : async {totalFELSold: Nat; totalICPFromFELSales: Nat; totalPurchases: Nat} {
        {
            totalFELSold = totalFELSold;
            totalICPFromFELSales = totalICPFromFELSales;
            totalPurchases = felPurchasesMap.size();
        }
    };
    
    // ====== GANG SYSTEM MANAGEMENT FUNCTIONS ======
    
    // Create a new pet gang
    public func createGang(name: Text, description: Text, petIds: [Nat], formation: GangFormation) : async Result.Result<PetGang, Text> {
        switch (stashes.get(msg.caller)) {
            case (?stash) {
                // Validate gang size (minimum 2, maximum 6 pets)
                if (petIds.size() < 2) {
                    return #err("Gang must have at least 2 pets")
                };
                if (petIds.size() > 6) {
                    return #err("Gang cannot have more than 6 pets")
                };
                
                // Verify all pets belong to the caller and are not already in a gang
                for (petId in petIds.vals()) {
                    let petFound = Array.find<Pet>(stash.pets, func(p) = p.id == petId);
                    switch (petFound) {
                        case (?pet) {
                            if (pet.owner != msg.caller) {
                                return #err("Pet " # Nat.toText(petId) # " does not belong to you")
                            };
                            
                            // Check if pet is already in another gang
                            let existingGang = Array.find<PetGang>(Iter.toArray(gangsMap.vals()), func(gang) {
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
                let totalPower = calculateGangPower(petIds, formation, stash.pets);
                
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
                
                gangsMap.put(nextGangId, newGang);
                nextGangId += 1;
                
                #ok(newGang)
            };
            case null {
                #err("Player stash not found. Please sync your game data first.")
            };
        }
    };
    
    // Add pets to an existing gang
    public func addPetsToGang(gangId: Nat, petIds: [Nat]) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId), stashes.get(msg.caller)) {
            case (?gang, ?stash) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang")
                };
                
                // Check gang size limit
                if (gang.members.size() + petIds.size() > 6) {
                    return #err("Gang would exceed maximum size of 6 pets")
                };
                
                // Verify pets and check they're not already in gangs
                for (petId in petIds.vals()) {
                    let petFound = Array.find<Pet>(stash.pets, func(p) = p.id == petId);
                    switch (petFound) {
                        case (?pet) {
                            if (pet.owner != msg.caller) {
                                return #err("Pet " # Nat.toText(petId) # " does not belong to you")
                            };
                            
                            // Check if already in this gang
                            if (Array.find<Nat>(gang.members, func(id) = id == petId) != null) {
                                return #err("Pet " # Nat.toText(petId) # " is already in this gang")
                            };
                            
                            // Check if in another gang
                            let existingGang = Array.find<PetGang>(Iter.toArray(gangsMap.vals()), func(g) {
                                g.id != gangId and Array.find<Nat>(g.members, func(id) = id == petId) != null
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
                
                let updatedMembers = Array.append(gang.members, petIds);
                let newTotalPower = calculateGangPower(updatedMembers, gang.formation, stash.pets);
                
                let updatedGang = {
                    gang with
                    members = updatedMembers;
                    totalPower = newTotalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Pets added to gang successfully")
            };
            case (_, _) {
                #err("Gang not found or player stash not available")
            };
        }
    };
    
    // Remove pets from a gang
    public func removePetsFromGang(gangId: Nat, petIds: [Nat]) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId), stashes.get(msg.caller)) {
            case (?gang, ?stash) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang")
                };
                
                let updatedMembers = Array.filter<Nat>(gang.members, func(id) {
                    Array.find<Nat>(petIds, func(removeId) = removeId == id) == null
                });
                
                if (updatedMembers.size() < 2) {
                    return #err("Gang must have at least 2 pets")
                };
                
                let newTotalPower = calculateGangPower(updatedMembers, gang.formation, stash.pets);
                
                let updatedGang = {
                    gang with
                    members = updatedMembers;
                    totalPower = newTotalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Pets removed from gang successfully")
            };
            case (_, _) {
                #err("Gang not found or player stash not available")
            };
        }
    };
    
    // Change gang formation
    public func setGangFormation(gangId: Nat, formation: GangFormation) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId), stashes.get(msg.caller)) {
            case (?gang, ?stash) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang")
                };
                
                let newTotalPower = calculateGangPower(gang.members, formation, stash.pets);
                
                let updatedGang = {
                    gang with
                    formation = formation;
                    totalPower = newTotalPower;
                };
                
                gangsMap.put(gangId, updatedGang);
                #ok("Gang formation updated successfully")
            };
            case (_, _) {
                #err("Gang not found or player stash not available")
            };
        }
    };
    
    // Delete a gang
    public func disbandGang(gangId: Nat) : async Result.Result<Text, Text> {
        switch (gangsMap.get(gangId)) {
            case (?gang) {
                if (gang.owner != msg.caller) {
                    return #err("You don't own this gang")
                };
                
                gangsMap.delete(gangId);
                #ok("Gang disbanded successfully")
            };
            case null {
                #err("Gang not found")
            };
        }
    };
    
    // ====== GANG BATTLE SYSTEM ======
    
    // Challenge another gang to battle
    public func challengeGang(challengerGangId: Nat, opponentGangId: Nat) : async Result.Result<GangBattle, Text> {
        switch (gangsMap.get(challengerGangId), gangsMap.get(opponentGangId), stashes.get(msg.caller)) {
            case (?challengerGang, ?opponentGang, ?challengerStash) {
                if (challengerGang.owner != msg.caller) {
                    return #err("You don't own the challenger gang")
                };
                
                if (challengerGang.id == opponentGang.id) {
                    return #err("Cannot challenge your own gang")
                };
                
                // Check if either gang is already in a battle
                let existingBattle = Array.find<GangBattle>(Iter.toArray(gangBattlesMap.vals()), func(battle) {
                    (battle.challengerGangId == challengerGangId or battle.opponentGangId == challengerGangId or
                     battle.challengerGangId == opponentGangId or battle.opponentGangId == opponentGangId) and
                    battle.status != #Completed and battle.status != #Cancelled
                });
                
                if (existingBattle != null) {
                    return #err("One of the gangs is already in an active battle")
                };
                
                let newBattle: GangBattle = {
                    id = nextGangBattleId;
                    challenger = msg.caller;
                    opponent = opponentGang.owner;
                    challengerGangId = challengerGangId;
                    opponentGangId = opponentGangId;
                    battleRounds = [];
                    status = #WaitingForOpponent;
                    winner = null;
                    createdAt = Time.now();
                    completedAt = null;
                };
                
                gangBattlesMap.put(nextGangBattleId, newBattle);
                nextGangBattleId += 1;
                
                #ok(newBattle)
            };
            case (_, _, _) {
                #err("Gang not found or player stash not available")
            };
        }
    };
    
    // Accept a gang battle challenge
    public func acceptGangChallenge(battleId: Nat) : async Result.Result<GangBattleResult, Text> {
        switch (gangBattlesMap.get(battleId), stashes.get(msg.caller)) {
            case (?battle, ?opponentStash) {
                if (battle.opponent != msg.caller) {
                    return #err("You are not the target of this challenge")
                };
                
                if (battle.status != #WaitingForOpponent) {
                    return #err("Battle is not waiting for opponent acceptance")
                };
                
                // Execute the gang battle
                switch (gangsMap.get(battle.challengerGangId), gangsMap.get(battle.opponentGangId), stashes.get(battle.challenger)) {
                    case (?challengerGang, ?opponentGang, ?challengerStash) {
                        let battleResult = executeGangBattle(challengerGang, opponentGang, challengerStash.pets, opponentStash.pets);
                        
                        let updatedBattle = {
                            battle with
                            status = #Completed;
                            winner = ?battleResult.winner;
                            completedAt = ?Time.now();
                            battleRounds = battleResult.battleRounds;
                        };
                        
                        gangBattlesMap.put(battleId, updatedBattle);
                        
                        // Update gang win/loss records
                        updateGangStats(battle.challengerGangId, battle.opponentGangId, battleResult.winner);
                        
                        // Distribute rewards
                        distributeGangBattleRewards(battleResult);
                        
                        let finalResult: GangBattleResult = {
                            winner = battleResult.winner;
                            totalRounds = battleResult.battleRounds.size();
                            challengerWins = battleResult.challengerWins;
                            opponentWins = battleResult.opponentWins;
                            experienceGained = battleResult.experienceGained;
                            mysteryBoxesWon = battleResult.mysteryBoxesWon;
                            felReward = battleResult.felReward;
                        };
                        
                        #ok(finalResult)
                    };
                    case (_, _, _) {
                        #err("Could not retrieve gang data for battle execution")
                    };
                }
            };
            case (_, _) {
                #err("Battle not found or player stash not available")
            };
        }
    };
    
    // Decline a gang battle challenge
    public func declineGangChallenge(battleId: Nat) : async Result.Result<Text, Text> {
        switch (gangBattlesMap.get(battleId)) {
            case (?battle) {
                if (battle.opponent != msg.caller) {
                    return #err("You are not the target of this challenge")
                };
                
                if (battle.status != #WaitingForOpponent) {
                    return #err("Battle is not waiting for opponent acceptance")
                };
                
                let updatedBattle = {
                    battle with
                    status = #Cancelled;
                    completedAt = ?Time.now();
                };
                
                gangBattlesMap.put(battleId, updatedBattle);
                #ok("Gang battle challenge declined")
            };
            case null {
                #err("Battle not found")
            };
        }
    };
    
    // ====== GANG UTILITY FUNCTIONS ======
    
    // Calculate total gang power with formation bonuses
    private func calculateGangPower(petIds: [Nat], formation: GangFormation, pets: [Pet]) : Nat {
        var totalPower: Nat = 0;
        
        for (petId in petIds.vals()) {
            switch (Array.find<Pet>(pets, func(p) = p.id == petId)) {
                case (?pet) {
                    let basePower = pet.attack + pet.defense + pet.maxHealth;
                    let bonusPower = switch (formation) {
                        case (#Offensive) { (basePower * 110) / 100 }; // +10% attack focus
                        case (#Defensive) { (basePower * 110) / 100 }; // +10% defense focus  
                        case (#Balanced) { (basePower * 105) / 100 };  // +5% all stats
                        case (#Swift) { (basePower * 115) / 100 };     // +15% energy bonus
                    };
                    totalPower += bonusPower;
                };
                case null {}; // Pet not found, skip
            }
        };
        
        totalPower
    };
    
    // Execute gang battle logic
    private func executeGangBattle(challengerGang: PetGang, opponentGang: PetGang, challengerPets: [Pet], opponentPets: [Pet]) : {
        battleRounds: [GangBattleRound];
        winner: Principal;
        challengerWins: Nat;
        opponentWins: Nat;
        experienceGained: [(Nat, Nat)];
        mysteryBoxesWon: [MysteryBoxTier];
        felReward: Nat;
    } {
        var rounds: [GangBattleRound] = [];
        var challengerWins: Nat = 0;
        var opponentWins: Nat = 0;
        var roundNumber: Nat = 1;
        
        let maxRounds = Nat.min(challengerGang.members.size(), opponentGang.members.size());
        
        // Fight each pet pair
        label battleLoop for (i in Iter.range(0, maxRounds - 1)) {
            if (i >= challengerGang.members.size() or i >= opponentGang.members.size()) {
                break battleLoop
            };
            
            let challengerPetId = challengerGang.members[i];
            let opponentPetId = opponentGang.members[i];
            
            switch (Array.find<Pet>(challengerPets, func(p) = p.id == challengerPetId), 
                    Array.find<Pet>(opponentPets, func(p) = p.id == opponentPetId)) {
                case (?challengerPet, ?opponentPet) {
                    let roundResult = executeGangRound(challengerPet, opponentPet, challengerGang.formation, opponentGang.formation, roundNumber);
                    rounds := Array.append(rounds, [roundResult]);
                    
                    switch (roundResult.winner) {
                        case (?winnerId) {
                            if (winnerId == challengerPetId) {
                                challengerWins += 1;
                            } else {
                                opponentWins += 1;
                            }
                        };
                        case null {}; // Draw
                    };
                    
                    roundNumber += 1;
                };
                case (_, _) {}; // Pet not found, skip round
            }
        };
        
        // Determine overall winner
        let winner = if (challengerWins > opponentWins) {
            challengerGang.owner
        } else if (opponentWins > challengerWins) {
            opponentGang.owner  
        } else {
            // Tie - winner determined by total gang power
            if (challengerGang.totalPower > opponentGang.totalPower) {
                challengerGang.owner
            } else {
                opponentGang.owner
            }
        };
        
        // Generate rewards
        let experienceGained = generateGangBattleExperience(challengerGang.members, opponentGang.members, winner == challengerGang.owner);
        let mysteryBoxesWon = generateGangBattleMysteryBoxes(rounds.size());
        let felReward = calculateGangBattleFELReward(challengerGang.totalPower, opponentGang.totalPower);
        
        {
            battleRounds = rounds;
            winner = winner;
            challengerWins = challengerWins;
            opponentWins = opponentWins;
            experienceGained = experienceGained;
            mysteryBoxesWon = mysteryBoxesWon;
            felReward = felReward;
        }
    };
    
    // Execute individual pet battle round with formation bonuses
    private func executeGangRound(challengerPet: Pet, opponentPet: Pet, challengerFormation: GangFormation, opponentFormation: GangFormation, roundNumber: Nat) : GangBattleRound {
        // Apply formation bonuses
        let challengerStats = applyFormationBonus(challengerPet, challengerFormation);
        let opponentStats = applyFormationBonus(opponentPet, opponentFormation);
        
        // Simple battle calculation
        let challengerDamage = Int.max(0, challengerStats.attack - opponentStats.defense);
        let opponentDamage = Int.max(0, opponentStats.attack - challengerStats.defense);
        
        let challengerEffectiveHealth = challengerStats.health;
        let opponentEffectiveHealth = opponentStats.health;
        
        // Determine winner based on damage and health
        let winner = if (challengerDamage <= 0 and opponentDamage <= 0) {
            null // Draw
        } else if (challengerDamage > opponentDamage) {
            ?challengerPet.id
        } else if (opponentDamage > challengerDamage) {
            ?opponentPet.id
        } else {
            // Equal damage - higher health wins
            if (challengerEffectiveHealth > opponentEffectiveHealth) {
                ?challengerPet.id
            } else {
                ?opponentPet.id
            }
        };
        
        let description = "Round " # Nat.toText(roundNumber) # ": " # challengerPet.name # " vs " # opponentPet.name # 
                         " - Challenger dealt " # Int.toText(challengerDamage) # " damage, Opponent dealt " # Int.toText(opponentDamage) # " damage";
        
        {
            roundNumber = roundNumber;
            challengerPetId = challengerPet.id;
            opponentPetId = opponentPet.id;
            challengerMove = #Attack; // Simplified for now
            opponentMove = #Attack;
            challengerDamage = challengerDamage;
            opponentDamage = opponentDamage;
            winner = winner;
            description = description;
        }
    };
    
    // Apply formation bonuses to pet stats
    private func applyFormationBonus(pet: Pet, formation: GangFormation) : {attack: Int; defense: Int; health: Int} {
        let baseAttack = Int.fromNat(pet.attack);
        let baseDefense = Int.fromNat(pet.defense);
        let baseHealth = Int.fromNat(pet.maxHealth);
        
        switch (formation) {
            case (#Offensive) {
                {
                    attack = (baseAttack * 110) / 100; // +10% attack
                    defense = baseDefense;
                    health = baseHealth;
                }
            };
            case (#Defensive) {
                {
                    attack = baseAttack;
                    defense = (baseDefense * 110) / 100; // +10% defense
                    health = baseHealth;
                }
            };
            case (#Balanced) {
                {
                    attack = (baseAttack * 105) / 100; // +5% attack
                    defense = (baseDefense * 105) / 100; // +5% defense  
                    health = (baseHealth * 105) / 100; // +5% health
                }
            };
            case (#Swift) {
                {
                    attack = (baseAttack * 108) / 100; // +8% attack for speed
                    defense = baseDefense;
                    health = baseHealth;
                }
            };
        }
    };
    
    // Update gang statistics after battle
    private func updateGangStats(challengerGangId: Nat, opponentGangId: Nat, winner: Principal) {
        switch (gangsMap.get(challengerGangId), gangsMap.get(opponentGangId)) {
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
                    gangsMap.put(challengerGangId, updatedChallenger);
                    gangsMap.put(opponentGangId, updatedOpponent);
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
                    gangsMap.put(challengerGangId, updatedChallenger);
                    gangsMap.put(opponentGangId, updatedOpponent);
                }
            };
            case (_, _) {}; // Gangs not found
        }
    };
    
    // Generate experience rewards for gang battle participants
    private func generateGangBattleExperience(challengerPets: [Nat], opponentPets: [Nat], challengerWon: Bool) : [(Nat, Nat)] {
        var rewards: [(Nat, Nat)] = [];
        
        // Winner gets more experience
        let winnerBonus: Nat = if (challengerWon) 50 else 25;
        let loserBonus: Nat = if (challengerWon) 25 else 50;
        
        // Challenger pets
        for (petId in challengerPets.vals()) {
            let xpGain = if (challengerWon) winnerBonus else loserBonus;
            rewards := Array.append(rewards, [(petId, xpGain)]);
        };
        
        // Opponent pets
        for (petId in opponentPets.vals()) {
            let xpGain = if (challengerWon) loserBonus else winnerBonus;
            rewards := Array.append(rewards, [(petId, xpGain)]);
        };
        
        rewards
    };
    
    // Generate mystery box rewards based on battle performance
    private func generateGangBattleMysteryBoxes(roundsPlayed: Nat) : [MysteryBoxTier] {
        var boxes: [MysteryBoxTier] = [];
        let seed = Int.abs(Time.now());
        
        // Base reward - always get at least one common box
        boxes := Array.append(boxes, [#Common]);
        
        // Bonus boxes based on rounds played
        if (roundsPlayed >= 3) {
            if ((seed % 100) < 30) { // 30% chance
                boxes := Array.append(boxes, [#Rare]);
            }
        };
        
        if (roundsPlayed >= 5) {
            if ((seed % 100) < 10) { // 10% chance
                boxes := Array.append(boxes, [#Legendary]);
            }
        };
        
        if (roundsPlayed == 6) { // Perfect gang size battle
            if ((seed % 1000) < 5) { // 0.5% chance
                boxes := Array.append(boxes, [#Unique]);
            }
        };
        
        boxes
    };
    
    // Calculate FEL reward based on gang powers
    private func calculateGangBattleFELReward(challengerPower: Nat, opponentPower: Nat) : Nat {
        let averagePower = (challengerPower + opponentPower) / 2;
        let baseFEL = 100; // Base FEL reward
        let powerBonus = averagePower / 50; // Additional FEL based on power
        
        baseFEL + powerBonus
    };
    
    // Distribute gang battle rewards to winners
    private func distributeGangBattleRewards(battleResult: {
        winner: Principal;
        experienceGained: [(Nat, Nat)];
        mysteryBoxesWon: [MysteryBoxTier];
        felReward: Nat;
    }) {
        // Update winner's stash with FEL reward
        switch (stashes.get(battleResult.winner)) {
            case (?stash) {
                let updatedStash = {
                    stash with
                    felBalance = stash.felBalance + battleResult.felReward;
                };
                stashes.put(battleResult.winner, updatedStash);
            };
            case null {};
        };
        
        // TODO: Apply experience gains to pets
        // TODO: Award mystery boxes to winner
    };
    
    // Gang System Query Functions
    public query func getMyGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangsMap.entries());
        Array.mapFilter<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) {
            if (gang.owner == msg.caller) { ?gang } else { null }
        })
    };
    
    public query func getGang(gangId: Nat) : async ?PetGang {
        gangsMap.get(gangId)
    };
    
    public query func getAllGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangsMap.entries());
        Array.map<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) = gang)
    };
    
    public query func getGangBattle(battleId: Nat) : async ?GangBattle {
        switch (gangBattlesMap.get(battleId)) {
            case (?battle) {
                if (battle.challenger == msg.caller or battle.opponent == msg.caller) {
                    ?battle
                } else { null }
            };
            case null { null };
        }
    };
    
    public query func getMyGangBattles() : async [GangBattle] {
        let allBattles = Iter.toArray(gangBattlesMap.entries());
        Array.mapFilter<(Nat, GangBattle), GangBattle>(allBattles, func((_, battle)) {
            if (battle.challenger == msg.caller or battle.opponent == msg.caller) {
                ?battle
            } else { null }
        })
    };
    
    public query func getTopGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangsMap.entries());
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
    
    public query func getGameStats() : async {playersCount: Nat; petsCount: Nat; resourcesCount: Nat; treasuryBalance: Nat; battlesCount: Nat; activeListings: Nat; felTokensCount: Nat; gangsCount: Nat} {
        let activeListingsCount = Array.foldLeft<MarketplaceListing, Nat>(Iter.toArray(listings.entries()), 0, func(acc, (_, listing)) {
            if (listing.isActive) acc + 1 else acc
        });
        
        {
            playersCount = players.size();
            petsCount = pets.size();
            resourcesCount = resources.size();
            treasuryBalance = gameTreasury;
            battlesCount = battles.size();
            activeListings = activeListingsCount;
            felTokensCount = felTokensMap.size();
            gangsCount = gangsMap.size();
        }
    };
};