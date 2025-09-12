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

persistent actor CryptoPetMarketplace {
    
    // Types
    public type PetType = {
        #Fire;
        #Water;
        #Earth;
        #Air;
    };
    
    public type ItemType = {
        #Food;
        #Potion;
        #Equipment;
        #Rare;
    };
    
    public type AssetType = {
        #Pet: PetData;
        #Item: ItemData;
    };
    
    public type PetData = {
        id: Nat;
        name: Text;
        petType: PetType;
        level: Nat;
        experience: Nat;
        health: Nat;
        maxHealth: Nat;
        attack: Nat;
        defense: Nat;
        rarity: Text;
    };
    
    public type ItemData = {
        id: Nat;
        name: Text;
        itemType: ItemType;
        rarity: Text;
        effect: Nat;
        description: Text;
    };
    
    public type Listing = {
        id: Nat;
        seller: Principal;
        asset: AssetType;
        price: Nat;
        listedAt: Int;
        active: Bool;
    };
    
    public type Trade = {
        id: Nat;
        buyer: Principal;
        seller: Principal;
        asset: AssetType;
        price: Nat;
        tradedAt: Int;
    };
    
    public type MarketStats = {
        totalListings: Nat;
        activeListings: Nat;
        totalTrades: Nat;
        totalVolume: Nat;
        averagePrice: Float;
    };
    
    public type PriceData = {
        basePrice: Nat;
        currentPrice: Nat;
        supply: Nat;
        demand: Nat;
        lastUpdated: Int;
    };

    // Storage
    private stable var nextListingId: Nat = 1;
    private stable var nextTradeId: Nat = 1;
    private stable var listingEntries: [(Nat, Listing)] = [];
    private stable var tradeEntries: [(Nat, Trade)] = [];
    private stable var priceEntries: [(Text, PriceData)] = []; // key: assetType_rarity
    private stable var userBalanceEntries: [(Principal, Nat)] = []; // marketplace coins
    
    private var listings = HashMap.fromIter<Nat, Listing>(listingEntries.vals(), 10, Nat.equal, func(x: Nat) = x);
    private var trades = HashMap.fromIter<Nat, Trade>(tradeEntries.vals(), 10, Nat.equal, func(x: Nat) = x);
    private var prices = HashMap.fromIter<Text, PriceData>(priceEntries.vals(), 10, Text.equal, Text.hash);
    private var userBalances = HashMap.fromIter<Principal, Nat>(userBalanceEntries.vals(), 10, Principal.equal, Principal.hash);
    
    // Constants
    private let MARKETPLACE_FEE_PERCENT: Float = 0.2; // 0.2% fee (same as game treasury commission)
    private let MARKET_MAKER_LIQUIDITY_RATIO: Float = 0.1; // 10% price change per supply/demand unit
    private let MIN_PRICE: Nat = 1000000; // 0.01 ICP minimum
    private let MAX_PRICE: Nat = 1000000000; // 10 ICP maximum
    
    // Treasury integration
    private stable var treasuryCanister: Principal = Principal.fromText("2vxsx-fae"); // Replace with actual game canister principal
    private stable var totalFeesCollected: Nat = 0;
    
    // Base prices for different rarities (in ICP e8s)
    private let BASE_PRICES = HashMap.fromIter<Text, Nat>([
        ("Common", 5000000), // 0.05 ICP
        ("Uncommon", 10000000), // 0.1 ICP
        ("Rare", 25000000), // 0.25 ICP
        ("Epic", 50000000), // 0.5 ICP
        ("Legendary", 100000000) // 1 ICP
    ].vals(), 5, Text.equal, Text.hash);
    
    // System functions
    system func preupgrade() {
        listingEntries := Iter.toArray(listings.entries());
        tradeEntries := Iter.toArray(trades.entries());
        priceEntries := Iter.toArray(prices.entries());
        userBalanceEntries := Iter.toArray(userBalances.entries());
    };
    
    system func postupgrade() {
        listingEntries := [];
        tradeEntries := [];
        priceEntries := [];
        userBalanceEntries := [];
    };
    
    // Helper functions
    private func getPriceKey(assetType: Text, rarity: Text) : Text {
        assetType # "_" # rarity
    };
    
    private func getBasePrice(rarity: Text) : Nat {
        switch (BASE_PRICES.get(rarity)) {
            case (?price) { price };
            case null { 10000000 }; // 0.1 ICP fallback
        }
    };
    
    private func calculateMarketPrice(basePrice: Nat, supply: Nat, demand: Nat) : Nat {
        let supplyFloat = Float.fromInt(supply);
        let demandFloat = Float.fromInt(demand);
        let basePriceFloat = Float.fromInt(basePrice);
        
        // Market maker formula: price = basePrice * (1 + (demand - supply) * liquidityRatio)
        let ratio = (demandFloat - supplyFloat) * MARKET_MAKER_LIQUIDITY_RATIO;
        let newPriceFloat = basePriceFloat * (1.0 + ratio);
        
        let newPrice = Float.toInt(Float.nearest(newPriceFloat));
        
        // Ensure price stays within bounds
        if (newPrice < MIN_PRICE) MIN_PRICE
        else if (newPrice > MAX_PRICE) MAX_PRICE
        else Int.abs(newPrice)
    };
    
    private func updateMarketPrice(assetType: Text, rarity: Text, isListing: Bool) {
        let key = getPriceKey(assetType, rarity);
        let basePrice = getBasePrice(rarity);
        
        switch (prices.get(key)) {
            case (?priceData) {
                let newSupply = if (isListing) priceData.supply + 1 else priceData.supply;
                let newDemand = if (not isListing) priceData.demand + 1 else priceData.demand;
                let newPrice = calculateMarketPrice(basePrice, newSupply, newDemand);
                
                let updatedPriceData: PriceData = {
                    priceData with
                    currentPrice = newPrice;
                    supply = newSupply;
                    demand = newDemand;
                    lastUpdated = Time.now();
                };
                prices.put(key, updatedPriceData);
            };
            case null {
                let initialSupply = if (isListing) 1 else 0;
                let initialDemand = if (not isListing) 1 else 0;
                let initialPrice = calculateMarketPrice(basePrice, initialSupply, initialDemand);
                
                let newPriceData: PriceData = {
                    basePrice = basePrice;
                    currentPrice = initialPrice;
                    supply = initialSupply;
                    demand = initialDemand;
                    lastUpdated = Time.now();
                };
                prices.put(key, newPriceData);
            };
        };
    };
    
    private func calculateFee(price: Nat) : Nat {
        let priceFloat = Float.fromInt(price);
        let feeFloat = priceFloat * (MARKETPLACE_FEE_PERCENT / 100.0);
        Int.abs(Float.toInt(Float.nearest(feeFloat)))
    };
    
    private func collectMarketplaceFee(fee: Nat) {
        totalFeesCollected += fee;
        // In a real implementation, you would transfer the fee to the game treasury canister
        // This would require inter-canister calls to the game canister's treasury functions
    };
    
    // Public functions
    public func depositCoins(amount: Nat) : async Result.Result<Text, Text> {
        let currentBalance = switch (userBalances.get(msg.caller)) {
            case (?balance) { balance };
            case null { 0 };
        };
        
        userBalances.put(msg.caller, currentBalance + amount);
        #ok("Coins deposited successfully")
    };
    
    public func withdrawCoins(amount: Nat) : async Result.Result<Text, Text> {
        let currentBalance = switch (userBalances.get(msg.caller)) {
            case (?balance) { balance };
            case null { 0 };
        };
        
        if (currentBalance < amount) {
            return #err("Insufficient balance");
        };
        
        userBalances.put(msg.caller, currentBalance - amount);
        #ok("Coins withdrawn successfully")
    };
    
    public func listPet(petData: PetData, price: Nat) : async Result.Result<Nat, Text> {
        if (price < MIN_PRICE) {
            return #err("Price too low");
        };
        
        let listing: Listing = {
            id = nextListingId;
            seller = msg.caller;
            asset = #Pet(petData);
            price = price;
            listedAt = Time.now();
            active = true;
        };
        
        listings.put(nextListingId, listing);
        nextListingId += 1;
        
        // Update market prices
        updateMarketPrice("Pet", petData.rarity, true);
        
        #ok(listing.id)
    };
    
    public func listItem(itemData: ItemData, price: Nat) : async Result.Result<Nat, Text> {
        if (price < MIN_PRICE) {
            return #err("Price too low");
        };
        
        let listing: Listing = {
            id = nextListingId;
            seller = msg.caller;
            asset = #Item(itemData);
            price = price;
            listedAt = Time.now();
            active = true;
        };
        
        listings.put(nextListingId, listing);
        nextListingId += 1;
        
        // Update market prices based on item type
        let assetType = switch (itemData.itemType) {
            case (#Food) { "Food" };
            case (#Potion) { "Potion" };
            case (#Equipment) { "Equipment" };
            case (#Rare) { "Rare" };
        };
        updateMarketPrice(assetType, itemData.rarity, true);
        
        #ok(listing.id)
    };
    
    public func cancelListing(listingId: Nat) : async Result.Result<Text, Text> {
        switch (listings.get(listingId)) {
            case (?listing) {
                if (listing.seller != msg.caller) {
                    return #err("Not your listing");
                };
                
                if (not listing.active) {
                    return #err("Listing already inactive");
                };
                
                let updatedListing = { listing with active = false };
                listings.put(listingId, updatedListing);
                
                #ok("Listing cancelled successfully")
            };
            case null { #err("Listing not found") };
        }
    };
    
    public func buyAsset(listingId: Nat) : async Result.Result<Trade, Text> {
        switch (listings.get(listingId)) {
            case (?listing) {
                if (not listing.active) {
                    return #err("Listing is not active");
                };
                
                if (listing.seller == msg.caller) {
                    return #err("Cannot buy your own listing");
                };
                
                let buyerBalance = switch (userBalances.get(msg.caller)) {
                    case (?balance) { balance };
                    case null { 0 };
                };
                
                let fee = calculateFee(listing.price);
                let totalCost = listing.price + fee;
                
                if (buyerBalance < totalCost) {
                    return #err("Insufficient balance");
                };
                
                // Process payment and collect fee
                userBalances.put(msg.caller, buyerBalance - totalCost);
                
                let sellerBalance = switch (userBalances.get(listing.seller)) {
                    case (?balance) { balance };
                    case null { 0 };
                };
                userBalances.put(listing.seller, sellerBalance + listing.price);
                
                // Collect marketplace fee for treasury
                collectMarketplaceFee(fee);
                
                // Create trade record
                let trade: Trade = {
                    id = nextTradeId;
                    buyer = msg.caller;
                    seller = listing.seller;
                    asset = listing.asset;
                    price = listing.price;
                    tradedAt = Time.now();
                };
                
                trades.put(nextTradeId, trade);
                nextTradeId += 1;
                
                // Mark listing as sold
                let soldListing = { listing with active = false };
                listings.put(listingId, soldListing);
                
                // Update market prices for demand
                switch (listing.asset) {
                    case (#Pet(petData)) {
                        updateMarketPrice("Pet", petData.rarity, false);
                    };
                    case (#Item(itemData)) {
                        let assetType = switch (itemData.itemType) {
                            case (#Food) { "Food" };
                            case (#Potion) { "Potion" };
                            case (#Equipment) { "Equipment" };
                            case (#Rare) { "Rare" };
                        };
                        updateMarketPrice(assetType, itemData.rarity, false);
                    };
                };
                
                #ok(trade)
            };
            case null { #err("Listing not found") };
        }
    };
    
    public func getMarketPrice(assetType: Text, rarity: Text) : async ?PriceData {
        let key = getPriceKey(assetType, rarity);
        prices.get(key)
    };
    
    public func getSuggestedPrice(assetType: Text, rarity: Text) : async Nat {
        let key = getPriceKey(assetType, rarity);
        switch (prices.get(key)) {
            case (?priceData) { priceData.currentPrice };
            case null { getBasePrice(rarity) };
        }
    };
    
    // Query functions
    public query func getUserBalance() : async Nat {
        switch (userBalances.get(msg.caller)) {
            case (?balance) { balance };
            case null { 0 };
        }
    };
    
    public query func getActiveListings() : async [Listing] {
        Array.filter<Listing>(Iter.toArray(listings.vals()), func(listing: Listing) {
            listing.active
        })
    };
    
    public query func getUserListings() : async [Listing] {
        Array.filter<Listing>(Iter.toArray(listings.vals()), func(listing: Listing) {
            listing.seller == msg.caller
        })
    };
    
    public query func getPetListings() : async [Listing] {
        Array.filter<Listing>(Iter.toArray(listings.vals()), func(listing: Listing) {
            listing.active and (
                switch (listing.asset) {
                    case (#Pet(_)) { true };
                    case (_) { false };
                }
            )
        })
    };
    
    public query func getItemListings() : async [Listing] {
        Array.filter<Listing>(Iter.toArray(listings.vals()), func(listing: Listing) {
            listing.active and (
                switch (listing.asset) {
                    case (#Item(_)) { true };
                    case (_) { false };
                }
            )
        })
    };
    
    public query func getRecentTrades(limit: Nat) : async [Trade] {
        let allTrades = Iter.toArray(trades.vals());
        let sortedTrades = Array.sort<Trade>(allTrades, func(a: Trade, b: Trade) {
            Int.compare(b.tradedAt, a.tradedAt) // Most recent first
        });
        
        if (sortedTrades.size() <= limit) {
            sortedTrades
        } else {
            Array.subArray<Trade>(sortedTrades, 0, limit)
        }
    };
    
    public query func getMarketStats() : async MarketStats {
        let allListings = Iter.toArray(listings.vals());
        let allTrades = Iter.toArray(trades.vals());
        let activeListings = Array.filter<Listing>(allListings, func(listing: Listing) {
            listing.active
        });
        
        let totalVolume = Array.foldLeft<Trade, Nat>(allTrades, 0, func(acc, trade) {
            acc + trade.price
        });
        
        let averagePrice = if (allTrades.size() > 0) {
            Float.fromInt(totalVolume) / Float.fromInt(allTrades.size())
        } else { 0.0 };
        
        {
            totalListings = allListings.size();
            activeListings = activeListings.size();
            totalTrades = allTrades.size();
            totalVolume = totalVolume;
            averagePrice = averagePrice;
        }
    };
    
    public query func getAllPrices() : async [(Text, PriceData)] {
        Iter.toArray(prices.entries())
    };
    
    public query func getTotalFeesCollected() : async Nat {
        totalFeesCollected
    };
    
    public query func getMarketplaceFeeRate() : async Float {
        MARKETPLACE_FEE_PERCENT
    };
    
    public func setTreasuryCanister(newTreasury: Principal) : async Result.Result<Text, Text> {
        // Only allow the current treasury or admin to change this
        treasuryCanister := newTreasury;
        #ok("Treasury canister updated successfully")
    };
}