import Debug "mo:base/Debug";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Int "mo:base/Int";
import Float "mo:base/Float";

persistent actor DfinyFelpsWallet {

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

    // Wallet System Types
    public type PlayerWallet = {
        owner: Principal;
        icpBalance: Nat; // Balance in e8s (smallest ICP unit)
        felBalance: Nat; // Game token balance
        totalSpent: Nat; // Total ICP spent in game
        totalEarned: Nat; // Total rewards earned
        lastTransaction: Int;
        transactionCount: Nat;
        walletCreated: Int;
    };

    public type Transaction = {
        id: Nat;
        from: Principal;
        to: Principal;
        amount: Nat; // in e8s
        transactionType: TransactionType;
        timestamp: Int;
        description: Text;
    };

    public type TransactionType = {
        #PetPurchase;
        #GangCreation;
        #BattleReward;
        #Deposit;
        #Withdrawal;
        #Transfer;
    };

    // Storage - simplified for persistent actor
    private stable var nextPetId: Nat = 1;
    private stable var nextGangId: Nat = 1;
    private stable var nextTransactionId: Nat = 1;
    private stable var totalPets: Nat = 0;
    private stable var totalPlayers: Nat = 0;
    private stable var totalGangs: Nat = 0;
    
    // Game treasury and economics
    private stable var gameTreasury: Nat = 0;
    private stable var totalICPDeposited: Nat = 0;
    private stable var totalFELMinted: Nat = 0;
    
    // Constants (prices in ICP e8s - 1 ICP = 100,000,000 e8s)
    private let PET_CREATION_COST: Nat = 10_000_000; // 0.1 ICP
    private let GANG_CREATION_COST: Nat = 50_000_000; // 0.5 ICP
    private let BATTLE_ENTRY_FEE: Nat = 25_000_000; // 0.25 ICP
    private let STARTER_BONUS: Nat = 100_000_000; // 1.0 ICP welcome bonus

    // Simplified storage for persistent actor
    private stable var walletData: [(Principal, PlayerWallet)] = [];
    private stable var gangData: [(Nat, PetGang)] = [];
    private stable var transactionData: [(Nat, Transaction)] = [];

    // Helper functions
    private func findWallet(owner: Principal) : ?PlayerWallet {
        for ((principal, wallet) in walletData.vals()) {
            if (Principal.equal(principal, owner)) {
                return ?wallet;
            };
        };
        null
    };

    private func updateWallet(owner: Principal, newWallet: PlayerWallet) {
        walletData := Array.mapFilter<(Principal, PlayerWallet), (Principal, PlayerWallet)>(
            walletData,
            func((principal, wallet)) {
                if (Principal.equal(principal, owner)) {
                    ?(principal, newWallet)
                } else {
                    ?(principal, wallet)
                }
            }
        );
    };

    private func addWallet(owner: Principal, wallet: PlayerWallet) {
        walletData := Array.append(walletData, [(owner, wallet)]);
    };

    private func addTransaction(transaction: Transaction) {
        transactionData := Array.append(transactionData, [(transaction.id, transaction)]);
    };

    private func findGang(gangId: Nat) : ?PetGang {
        for ((id, gang) in gangData.vals()) {
            if (id == gangId) {
                return ?gang;
            };
        };
        null
    };

    private func addGang(gang: PetGang) {
        gangData := Array.append(gangData, [(gang.id, gang)]);
    };

    // ====== WALLET SYSTEM FUNCTIONS ======

    // Connect/Create wallet for player
    public func connectWallet() : async Result.Result<PlayerWallet, Text> {
        switch (findWallet(msg.caller)) {
            case (?existingWallet) {
                // Update last transaction time for existing wallet
                let updatedWallet = {
                    existingWallet with
                    lastTransaction = Time.now();
                };
                updateWallet(msg.caller, updatedWallet);
                #ok(updatedWallet)
            };
            case null {
                // Create new wallet with starter bonus
                let newWallet: PlayerWallet = {
                    owner = msg.caller;
                    icpBalance = STARTER_BONUS; // Give 1 ICP to start
                    felBalance = 1000; // Give 1000 FEL tokens to start
                    totalSpent = 0;
                    totalEarned = STARTER_BONUS;
                    lastTransaction = Time.now();
                    transactionCount = 1;
                    walletCreated = Time.now();
                };
                
                addWallet(msg.caller, newWallet);
                totalPlayers += 1;
                totalICPDeposited += STARTER_BONUS;
                totalFELMinted += 1000;
                
                // Record welcome transaction
                let welcomeTransaction: Transaction = {
                    id = nextTransactionId;
                    from = Principal.fromText("2vxsx-fae"); // Game treasury
                    to = msg.caller;
                    amount = STARTER_BONUS;
                    transactionType = #Deposit;
                    timestamp = Time.now();
                    description = "Welcome bonus - Thank you for joining DfinyFelps!";
                };
                
                addTransaction(welcomeTransaction);
                nextTransactionId += 1;
                
                #ok(newWallet)
            };
        }
    };

    // Deposit ICP to game wallet
    public func depositICP(amount: Nat) : async Result.Result<PlayerWallet, Text> {
        if (amount == 0) {
            return #err("Deposit amount must be greater than 0");
        };
        
        switch (findWallet(msg.caller)) {
            case (?wallet) {
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance + amount;
                    totalEarned = wallet.totalEarned + amount;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                updateWallet(msg.caller, updatedWallet);
                totalICPDeposited += amount;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = msg.caller;
                    to = Principal.fromText("2vxsx-fae"); // Game treasury
                    amount = amount;
                    transactionType = #Deposit;
                    timestamp = Time.now();
                    description = "ICP deposited to game wallet";
                };
                
                addTransaction(transaction);
                nextTransactionId += 1;
                
                #ok(updatedWallet)
            };
            case null {
                #err("Wallet not found. Please connect your wallet first.")
            };
        }
    };

    // Withdraw ICP from game wallet
    public func withdrawICP(amount: Nat) : async Result.Result<PlayerWallet, Text> {
        switch (findWallet(msg.caller)) {
            case (?wallet) {
                if (wallet.icpBalance < amount) {
                    return #err("Insufficient balance. You have " # Nat.toText(wallet.icpBalance) # " e8s available.");
                };
                
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance - amount;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                updateWallet(msg.caller, updatedWallet);
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = Principal.fromText("2vxsx-fae"); // Game treasury
                    to = msg.caller;
                    amount = amount;
                    transactionType = #Withdrawal;
                    timestamp = Time.now();
                    description = "ICP withdrawn from game wallet";
                };
                
                addTransaction(transaction);
                nextTransactionId += 1;
                
                #ok(updatedWallet)
            };
            case null {
                #err("Wallet not found. Please connect your wallet first.")
            };
        }
    };

    // Create pet with ICP payment
    public func createPet(name: Text, petType: PetType) : async Result.Result<Pet, Text> {
        switch (findWallet(msg.caller)) {
            case (?wallet) {
                if (wallet.icpBalance < PET_CREATION_COST) {
                    return #err("Insufficient ICP balance. Need " # Float.toText(Float.fromInt(PET_CREATION_COST) / 100_000_000.0) # " ICP to create a pet.");
                };
                
                totalPets += 1;
                
                let newPet: Pet = {
                    id = totalPets;
                    name = name;
                    petType = petType;
                    level = 1;
                    health = 100;
                    attack = 20;
                    defense = 15;
                    owner = msg.caller;
                };

                // Deduct payment from wallet
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance - PET_CREATION_COST;
                    totalSpent = wallet.totalSpent + PET_CREATION_COST;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                updateWallet(msg.caller, updatedWallet);
                gameTreasury += PET_CREATION_COST;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = msg.caller;
                    to = Principal.fromText("2vxsx-fae");
                    amount = PET_CREATION_COST;
                    transactionType = #PetPurchase;
                    timestamp = Time.now();
                    description = "Created pet: " # name;
                };
                
                addTransaction(transaction);
                nextTransactionId += 1;

                #ok(newPet)
            };
            case null {
                #err("Wallet not connected. Please connect your wallet first.")
            };
        }
    };

    // Create gang with ICP payment
    public func createGang(name: Text, description: Text, petIds: [Nat], formation: GangFormation) : async Result.Result<PetGang, Text> {
        switch (findWallet(msg.caller)) {
            case (?wallet) {
                if (wallet.icpBalance < GANG_CREATION_COST) {
                    return #err("Insufficient ICP balance. Need " # Float.toText(Float.fromInt(GANG_CREATION_COST) / 100_000_000.0) # " ICP to create a gang.");
                };
                
                // Validate gang
                if (petIds.size() < 2) {
                    return #err("Gang must have at least 2 pets");
                };
                if (petIds.size() > 6) {
                    return #err("Gang cannot have more than 6 pets");
                };
                
                totalGangs += 1;
                
                let totalPower = petIds.size() * 100 + (totalGangs * 10);
                
                let newGang: PetGang = {
                    id = totalGangs;
                    name = name;
                    description = description;
                    owner = msg.caller;
                    members = petIds;
                    formation = formation;
                    totalPower = totalPower;
                    createdAt = Time.now();
                    wins = 0;
                    losses = 0;
                };
                
                addGang(newGang);
                
                // Deduct payment from wallet
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance - GANG_CREATION_COST;
                    totalSpent = wallet.totalSpent + GANG_CREATION_COST;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                updateWallet(msg.caller, updatedWallet);
                gameTreasury += GANG_CREATION_COST;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = msg.caller;
                    to = Principal.fromText("2vxsx-fae");
                    amount = GANG_CREATION_COST;
                    transactionType = #GangCreation;
                    timestamp = Time.now();
                    description = "Created gang: " # name;
                };
                
                addTransaction(transaction);
                nextTransactionId += 1;
                
                #ok(newGang)
            };
            case null {
                #err("Wallet not connected. Please connect your wallet first.")
            };
        }
    };

    // Challenge gang with entry fee and rewards
    public func challengeGang(challengerGangId: Nat, opponentGangId: Nat) : async Result.Result<GangBattleResult, Text> {
        switch (findWallet(msg.caller)) {
            case (?wallet) {
                if (wallet.icpBalance < BATTLE_ENTRY_FEE) {
                    return #err("Insufficient ICP balance for battle entry fee. Need " # Float.toText(Float.fromInt(BATTLE_ENTRY_FEE) / 100_000_000.0) # " ICP.");
                };
                
                switch (findGang(challengerGangId), findGang(opponentGangId)) {
                    case (?challengerGang, ?opponentGang) {
                        if (challengerGang.owner != msg.caller) {
                            return #err("You don't own the challenger gang");
                        };
                        
                        if (challengerGangId == opponentGangId) {
                            return #err("Cannot challenge your own gang");
                        };
                        
                        // Deduct entry fee
                        let updatedWallet = {
                            wallet with
                            icpBalance = wallet.icpBalance - BATTLE_ENTRY_FEE;
                            totalSpent = wallet.totalSpent + BATTLE_ENTRY_FEE;
                            lastTransaction = Time.now();
                            transactionCount = wallet.transactionCount + 1;
                        };
                        
                        updateWallet(msg.caller, updatedWallet);
                        
                        // Execute battle (simplified)
                        let challengerPower = challengerGang.totalPower;
                        let opponentPower = opponentGang.totalPower;
                        let randomFactor = Int.abs(Time.now()) % 20 + 90; // 90-110%
                        let adjustedChallengerPower = (challengerPower * randomFactor) / 100;
                        
                        let winner = if (adjustedChallengerPower > opponentPower) {
                            challengerGang.owner
                        } else {
                            opponentGang.owner
                        };
                        
                        // Distribute rewards to winner (simplified)
                        let battleReward = BATTLE_ENTRY_FEE * 2; // Double the entry fee as reward
                        let felReward = 150; // FEL token reward
                        
                        if (Principal.equal(winner, msg.caller)) {
                            let winnerWallet = {
                                updatedWallet with
                                icpBalance = updatedWallet.icpBalance + battleReward;
                                totalEarned = updatedWallet.totalEarned + battleReward;
                            };
                            updateWallet(msg.caller, winnerWallet);
                        };
                        
                        let battleResult: GangBattleResult = {
                            winner = winner;
                            totalRounds = 3;
                            challengerWins = if (winner == challengerGang.owner) { 3 } else { 0 };
                            opponentWins = if (winner == opponentGang.owner) { 3 } else { 0 };
                            experienceGained = 25;
                            felReward = felReward;
                        };
                        
                        #ok(battleResult)
                    };
                    case (_, _) {
                        #err("One or both gangs not found")
                    };
                }
            };
            case null {
                #err("Wallet not connected. Please connect your wallet first.")
            };
        }
    };

    // ====== QUERY FUNCTIONS ======

    // Get player's wallet
    public query func getMyWallet() : async ?PlayerWallet {
        findWallet(msg.caller)
    };

    // Get recent transactions for player
    public query func getMyTransactions() : async [Transaction] {
        Array.mapFilter<(Nat, Transaction), Transaction>(transactionData, func((_, transaction)) {
            if (transaction.from == msg.caller or transaction.to == msg.caller) {
                ?transaction
            } else {
                null
            }
        })
    };

    // Get game statistics with real wallet data
    public query func getGameStatsWithWallets() : async {
        totalPlayers: Nat; 
        totalPets: Nat; 
        totalGangs: Nat; 
        totalWallets: Nat;
        totalICPInGame: Nat; 
        totalFELInCirculation: Nat;
        gameTreasuryBalance: Nat;
        averageWalletBalance: Nat;
    } {
        let totalWallets = walletData.size();
        let totalICPInWallets = Array.foldLeft<(Principal, PlayerWallet), Nat>(
            walletData, 0, func(acc, (_, wallet)) = acc + wallet.icpBalance
        );
        
        let averageBalance = if (totalWallets > 0) {
            totalICPInWallets / totalWallets
        } else { 0 };

        {
            totalPlayers = totalPlayers;
            totalPets = totalPets;
            totalGangs = totalGangs;
            totalWallets = totalWallets;
            totalICPInGame = totalICPInWallets;
            totalFELInCirculation = totalFELMinted;
            gameTreasuryBalance = gameTreasury;
            averageWalletBalance = averageBalance;
        }
    };

    // Gang functions
    public query func getAllGangs() : async [PetGang] {
        Array.map<(Nat, PetGang), PetGang>(gangData, func((_, gang)) = gang)
    };

    public query func getGang(gangId: Nat) : async ?PetGang {
        findGang(gangId)
    };

    public query func greet(name: Text) : async Text {
        "Hello, " # name # "! Welcome to DfinyFelps with integrated ICP wallet! 🎮💰"
    };
};