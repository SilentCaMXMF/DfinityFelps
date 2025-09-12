import Debug "mo:base/Debug";
import Result "mo:base/Result";
import Text "mo:base/Text";
import Nat "mo:base/Nat";
import Principal "mo:base/Principal";
import Time "mo:base/Time";
import Array "mo:base/Array";
import Iter "mo:base/Iter";
import HashMap "mo:base/HashMap";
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

    public type WalletStats = {
        totalWallets: Nat;
        totalICPInGame: Nat;
        totalFELInCirculation: Nat;
        totalTransactions: Nat;
        averageWalletBalance: Nat;
        topWalletBalance: Nat;
    };

    // Storage
    private stable var nextPetId: Nat = 1;
    private stable var nextGangId: Nat = 1;
    private stable var nextTransactionId: Nat = 1;
    private stable var totalPets: Nat = 0;
    private stable var totalPlayers: Nat = 0;
    private stable var totalGangs: Nat = 0;
    
    // Wallet storage
    private stable var walletEntries: [(Principal, PlayerWallet)] = [];
    private stable var transactionEntries: [(Nat, Transaction)] = [];
    private stable var gangsData: [(Nat, PetGang)] = [];
    
    // Game treasury and economics
    private stable var gameTreasury: Nat = 0;
    private stable var totalICPDeposited: Nat = 0;
    private stable var totalFELMinted: Nat = 0;
    
    // Constants (prices in ICP e8s - 1 ICP = 100,000,000 e8s)
    private let PET_CREATION_COST: Nat = 10_000_000; // 0.1 ICP
    private let GANG_CREATION_COST: Nat = 50_000_000; // 0.5 ICP
    private let BATTLE_ENTRY_FEE: Nat = 25_000_000; // 0.25 ICP
    private let STARTER_BONUS: Nat = 100_000_000; // 1.0 ICP welcome bonus
    
    // Initialize in-memory structures
    private var wallets = HashMap.fromIter<Principal, PlayerWallet>(walletEntries.vals(), 10, Principal.equal, Principal.hash);
    private var transactions = HashMap.fromIter<Nat, Transaction>(transactionEntries.vals(), 100, Nat.equal, Nat.hash);
    private var gangs = HashMap.fromIter<Nat, PetGang>(gangsData.vals(), 10, Nat.equal, Nat.hash);

    // System functions
    system func preupgrade() {
        walletEntries := Iter.toArray(wallets.entries());
        transactionEntries := Iter.toArray(transactions.entries());
        gangsData := Iter.toArray(gangs.entries());
    };

    system func postupgrade() {
        walletEntries := [];
        transactionEntries := [];
        gangsData := [];
    };

    // ====== WALLET SYSTEM FUNCTIONS ======

    // Connect/Create wallet for player (legacy version)
    public func connectWallet() : async Result.Result<PlayerWallet, Text> {
        let caller = msg.caller;
        
        switch (wallets.get(caller)) {
            case (?existingWallet) {
                // Update last transaction time for existing wallet
                let updatedWallet = {
                    existingWallet with
                    lastTransaction = Time.now();
                };
                wallets.put(caller, updatedWallet);
                #ok(updatedWallet)
            };
            case null {
                // Create new wallet with starter bonus
                let newWallet: PlayerWallet = {
                    owner = caller;
                    icpBalance = STARTER_BONUS; // Give 1 ICP to start
                    felBalance = 1000; // Give 1000 FEL tokens to start
                    totalSpent = 0;
                    totalEarned = STARTER_BONUS;
                    lastTransaction = Time.now();
                    transactionCount = 1;
                    walletCreated = Time.now();
                };
                
                wallets.put(caller, newWallet);
                totalPlayers += 1;
                totalICPDeposited += STARTER_BONUS;
                totalFELMinted += 1000;
                
                // Record welcome transaction
                let welcomeTransaction: Transaction = {
                    id = nextTransactionId;
                    from = Principal.fromText("2vxsx-fae"); // Game treasury
                    to = caller;
                    amount = STARTER_BONUS;
                    transactionType = #Deposit;
                    timestamp = Time.now();
                    description = "Welcome bonus - Thank you for joining DfinyFelps!";
                };
                
                transactions.put(nextTransactionId, welcomeTransaction);
                nextTransactionId += 1;
                
                #ok(newWallet)
            };
        }
    };
    
    // Connect/Create wallet with specific principal (for wallet recovery)
    public func connectWalletWithPrincipal(principalText: Text) : async Result.Result<PlayerWallet, Text> {
        // Parse the principal from text
        let walletPrincipal = switch (Principal.fromText(principalText)) {
            case (principal) { principal };
        };
        
        switch (wallets.get(walletPrincipal)) {
            case (?existingWallet) {
                // Update last transaction time for existing wallet
                let updatedWallet = {
                    existingWallet with
                    lastTransaction = Time.now();
                };
                wallets.put(walletPrincipal, updatedWallet);
                #ok(updatedWallet)
            };
            case null {
                // Create new wallet - no starter bonus for recovered wallets
                // They should already have funds on the actual ICP ledger
                let newWallet: PlayerWallet = {
                    owner = walletPrincipal;
                    icpBalance = 0; // Will be updated from real ledger balance
                    felBalance = 0; // No starting FEL for recovered wallets
                    totalSpent = 0;
                    totalEarned = 0;
                    lastTransaction = Time.now();
                    transactionCount = 0;
                    walletCreated = Time.now();
                };
                
                wallets.put(walletPrincipal, newWallet);
                totalPlayers += 1;
                
                #ok(newWallet)
            };
        }
    };
    
    // Update wallet balance from external source (like ICP ledger)
    public func updateWalletBalance(principalText: Text, newIcpBalance: Nat) : async Result.Result<PlayerWallet, Text> {
        let walletPrincipal = switch (Principal.fromText(principalText)) {
            case (principal) { principal };
        };
        
        switch (wallets.get(walletPrincipal)) {
            case (?wallet) {
                let updatedWallet = {
                    wallet with
                    icpBalance = newIcpBalance;
                    lastTransaction = Time.now();
                };
                wallets.put(walletPrincipal, updatedWallet);
                #ok(updatedWallet)
            };
            case null {
                #err("Wallet not found for principal: " # principalText)
            };
        }
    };
    
    // Get wallet by principal text (for recovery purposes)
    public query func getWalletByPrincipal(principalText: Text) : async Result.Result<PlayerWallet, Text> {
        let walletPrincipal = switch (Principal.fromText(principalText)) {
            case (principal) { principal };
        };
        
        switch (wallets.get(walletPrincipal)) {
            case (?wallet) {
                #ok(wallet)
            };
            case null {
                #err("Wallet not found for principal: " # principalText)
            };
        }
    };

    // Deposit ICP to game wallet
    public func depositICP(amount: Nat) : async Result.Result<PlayerWallet, Text> {
        let caller = msg.caller;
        
        if (amount == 0) {
            return #err("Deposit amount must be greater than 0");
        };
        
        switch (wallets.get(caller)) {
            case (?wallet) {
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance + amount;
                    totalEarned = wallet.totalEarned + amount;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                wallets.put(caller, updatedWallet);
                totalICPDeposited += amount;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = caller;
                    to = Principal.fromText("2vxsx-fae"); // Game treasury
                    amount = amount;
                    transactionType = #Deposit;
                    timestamp = Time.now();
                    description = "ICP deposited to game wallet";
                };
                
                transactions.put(nextTransactionId, transaction);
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
        let caller = msg.caller;
        
        switch (wallets.get(caller)) {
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
                
                wallets.put(caller, updatedWallet);
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = Principal.fromText("2vxsx-fae"); // Game treasury
                    to = caller;
                    amount = amount;
                    transactionType = #Withdrawal;
                    timestamp = Time.now();
                    description = "ICP withdrawn from game wallet";
                };
                
                transactions.put(nextTransactionId, transaction);
                nextTransactionId += 1;
                
                #ok(updatedWallet)
            };
            case null {
                #err("Wallet not found. Please connect your wallet first.")
            };
        }
    };

    // ====== GAME FUNCTIONS WITH WALLET INTEGRATION ======

    // Create pet with ICP payment
    public func createPet(name: Text, petType: PetType) : async Result.Result<Pet, Text> {
        let caller = msg.caller;
        
        switch (wallets.get(caller)) {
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
                    owner = caller;
                };

                // Deduct payment from wallet
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance - PET_CREATION_COST;
                    totalSpent = wallet.totalSpent + PET_CREATION_COST;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                wallets.put(caller, updatedWallet);
                gameTreasury += PET_CREATION_COST;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = caller;
                    to = Principal.fromText("2vxsx-fae");
                    amount = PET_CREATION_COST;
                    transactionType = #PetPurchase;
                    timestamp = Time.now();
                    description = "Created pet: " # name;
                };
                
                transactions.put(nextTransactionId, transaction);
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
        let caller = msg.caller;
        
        switch (wallets.get(caller)) {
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
                    owner = caller;
                    members = petIds;
                    formation = formation;
                    totalPower = totalPower;
                    createdAt = Time.now();
                    wins = 0;
                    losses = 0;
                };
                
                gangs.put(totalGangs, newGang);
                
                // Deduct payment from wallet
                let updatedWallet = {
                    wallet with
                    icpBalance = wallet.icpBalance - GANG_CREATION_COST;
                    totalSpent = wallet.totalSpent + GANG_CREATION_COST;
                    lastTransaction = Time.now();
                    transactionCount = wallet.transactionCount + 1;
                };
                
                wallets.put(caller, updatedWallet);
                gameTreasury += GANG_CREATION_COST;
                
                // Record transaction
                let transaction: Transaction = {
                    id = nextTransactionId;
                    from = caller;
                    to = Principal.fromText("2vxsx-fae");
                    amount = GANG_CREATION_COST;
                    transactionType = #GangCreation;
                    timestamp = Time.now();
                    description = "Created gang: " # name;
                };
                
                transactions.put(nextTransactionId, transaction);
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
        let caller = msg.caller;
        
        switch (wallets.get(caller)) {
            case (?wallet) {
                if (wallet.icpBalance < BATTLE_ENTRY_FEE) {
                    return #err("Insufficient ICP balance for battle entry fee. Need " # Float.toText(Float.fromInt(BATTLE_ENTRY_FEE) / 100_000_000.0) # " ICP.");
                };
                
                switch (gangs.get(challengerGangId), gangs.get(opponentGangId)) {
                    case (?challengerGang, ?opponentGang) {
                        if (challengerGang.owner != caller) {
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
                        
                        wallets.put(caller, updatedWallet);
                        
                        // Execute battle
                        let challengerPower = challengerGang.totalPower;
                        let opponentPower = opponentGang.totalPower;
                        let randomFactor = Int.abs(Time.now()) % 20 + 90; // 90-110%
                        let adjustedChallengerPower = (challengerPower * randomFactor) / 100;
                        
                        let winner = if (adjustedChallengerPower > opponentPower) {
                            challengerGang.owner
                        } else {
                            opponentGang.owner
                        };
                        
                        // Distribute rewards to winner
                        let battleReward = BATTLE_ENTRY_FEE * 2; // Double the entry fee as reward
                        let felReward = 150; // FEL token reward
                        
                        switch (wallets.get(winner)) {
                            case (?winnerWallet) {
                                let updatedWinnerWallet = {
                                    winnerWallet with
                                    icpBalance = winnerWallet.icpBalance + battleReward;
                                    felBalance = winnerWallet.felBalance + felReward;
                                    totalEarned = winnerWallet.totalEarned + battleReward;
                                    lastTransaction = Time.now();
                                    transactionCount = winnerWallet.transactionCount + 1;
                                };
                                
                                wallets.put(winner, updatedWinnerWallet);
                                
                                // Record reward transaction
                                let rewardTransaction: Transaction = {
                                    id = nextTransactionId;
                                    from = Principal.fromText("2vxsx-fae");
                                    to = winner;
                                    amount = battleReward;
                                    transactionType = #BattleReward;
                                    timestamp = Time.now();
                                    description = "Gang battle victory reward";
                                };
                                
                                transactions.put(nextTransactionId, rewardTransaction);
                                nextTransactionId += 1;
                            };
                            case null {};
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
        wallets.get(msg.caller)
    };

    // Get wallet by principal
    public query func getWallet(principal: Principal) : async ?PlayerWallet {
        wallets.get(principal)
    };

    // Get recent transactions for player
    public query func getMyTransactions() : async [Transaction] {
        let caller = msg.caller;
        let allTransactions = Iter.toArray(transactions.entries());
        Array.mapFilter<(Nat, Transaction), Transaction>(allTransactions, func((_, transaction)) {
            if (transaction.from == caller or transaction.to == caller) {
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
        let allWallets = Iter.toArray(wallets.entries());
        let totalICPInWallets = Array.foldLeft<(Principal, PlayerWallet), Nat>(
            allWallets, 0, func(acc, (_, wallet)) = acc + wallet.icpBalance
        );
        
        let averageBalance = if (allWallets.size() > 0) {
            totalICPInWallets / allWallets.size()
        } else { 0 };

        {
            totalPlayers = totalPlayers;
            totalPets = totalPets;
            totalGangs = totalGangs;
            totalWallets = wallets.size();
            totalICPInGame = totalICPInWallets;
            totalFELInCirculation = totalFELMinted;
            gameTreasuryBalance = gameTreasury;
            averageWalletBalance = averageBalance;
        }
    };

    // Gang functions (unchanged)
    public query func getAllGangs() : async [PetGang] {
        let allGangs = Iter.toArray(gangs.entries());
        Array.map<(Nat, PetGang), PetGang>(allGangs, func((_, gang)) = gang)
    };

    public query func getGang(gangId: Nat) : async ?PetGang {
        gangs.get(gangId)
    };

    public query func greet(name: Text) : async Text {
        "Hello, " # name # "! Welcome to DfinyFelps with integrated ICP wallet! 🎮💰"
    };

    // Get wallet stats for leaderboard
    public query func getTopWallets() : async [PlayerWallet] {
        let allWallets = Iter.toArray(wallets.entries());
        let walletsArray = Array.map<(Principal, PlayerWallet), PlayerWallet>(allWallets, func((_, wallet)) = wallet);
        
        // Sort by ICP balance (descending)
        Array.sort<PlayerWallet>(walletsArray, func(a, b) {
            if (a.icpBalance > b.icpBalance) #less else #greater
        })
    };
};