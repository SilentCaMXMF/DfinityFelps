/**
 * ICP Wallet Recovery Service - Browser Compatible Version
 * Handles wallet creation, recovery from mnemonic phrases, and ICP ledger integration
 */

// Import BIP39 for browser (using CDN)
// <script src="https://unpkg.com/bip39@3.0.4/src/index.js"></script>

class ICPWalletRecovery {
    constructor(network = 'local') {
        this.network = network;
        this.host = network === 'local' 
            ? 'http://127.0.0.1:4943' 
            : 'https://ic0.app';
        
        // ICP Ledger Canister ID
        this.ledgerCanisterId = 'rrkah-fqaaa-aaaaa-aaaaq-cai';
        
        // Price tracking
        this.currentICPPrice = null;
        this.priceUpdateInterval = null;
        this.lastPriceUpdate = null;
        
        this.initialized = false;
    }

    /**
     * Initialize the wallet service
     */
    async initialize() {
        if (this.initialized) return;
        
        try {
            // In a real implementation, you'd initialize the agent here
            console.log(`Initializing wallet service for ${this.network} network`);
            
            // Initialize ICP price tracking
            await this.updateICPPrice();
            this.startPriceUpdates();
            
            this.initialized = true;
        } catch (error) {
            throw new Error(`Failed to initialize wallet service: ${error.message}`);
        }
    }
    
    /**
     * Fetch current ICP price from multiple APIs
     */
    async fetchICPPrice() {
        const priceAPIs = [
            {
                name: 'CoinGecko',
                url: 'https://api.coingecko.com/api/v3/simple/price?ids=internet-computer&vs_currencies=usd',
                parser: (data) => data['internet-computer']?.usd
            },
            {
                name: 'CoinMarketCap Proxy',
                url: 'https://api.coinbase.com/v2/exchange-rates?currency=ICP',
                parser: (data) => parseFloat(data?.data?.rates?.USD)
            },
            {
                name: 'Backup API',
                url: 'https://api.binance.com/api/v3/ticker/price?symbol=ICPUSDT',
                parser: (data) => parseFloat(data?.price)
            }
        ];
        
        for (const api of priceAPIs) {
            try {
                console.log(`Fetching ICP price from ${api.name}...`);
                const response = await fetch(api.url);
                
                if (!response.ok) {
                    throw new Error(`HTTP ${response.status}`);
                }
                
                const data = await response.json();
                const price = api.parser(data);
                
                if (price && price > 0) {
                    console.log(`✅ ICP price from ${api.name}: $${price}`);
                    return {
                        price: price,
                        source: api.name,
                        timestamp: new Date().toISOString()
                    };
                }
            } catch (error) {
                console.warn(`❌ Failed to fetch price from ${api.name}:`, error.message);
                continue;
            }
        }
        
        // Fallback to mock price if all APIs fail
        console.warn('⚠️ All price APIs failed, using mock price');
        return {
            price: 8.50, // Mock price
            source: 'Mock (APIs unavailable)',
            timestamp: new Date().toISOString()
        };
    }
    
    /**
     * Update current ICP price
     */
    async updateICPPrice() {
        try {
            const priceData = await this.fetchICPPrice();
            this.currentICPPrice = priceData;
            this.lastPriceUpdate = new Date().toISOString();
            
            // Store price history
            this.storePriceHistory(priceData);
            
            return priceData;
        } catch (error) {
            console.error('Failed to update ICP price:', error);
            return null;
        }
    }
    
    /**
     * Start automatic price updates
     */
    startPriceUpdates() {
        // Update price every 5 minutes
        if (this.priceUpdateInterval) {
            clearInterval(this.priceUpdateInterval);
        }
        
        this.priceUpdateInterval = setInterval(async () => {
            await this.updateICPPrice();
        }, 5 * 60 * 1000); // 5 minutes
    }
    
    /**
     * Stop price updates
     */
    stopPriceUpdates() {
        if (this.priceUpdateInterval) {
            clearInterval(this.priceUpdateInterval);
            this.priceUpdateInterval = null;
        }
    }
    
    /**
     * Store price history for tracking
     */
    storePriceHistory(priceData) {
        try {
            const history = this.getPriceHistory();
            
            // Keep only last 100 price points
            if (history.length >= 100) {
                history.shift();
            }
            
            history.push(priceData);
            
            if (typeof localStorage !== 'undefined') {
                localStorage.setItem('icp_price_history', JSON.stringify(history));
            }
        } catch (error) {
            console.error('Failed to store price history:', error);
        }
    }
    
    /**
     * Get price history
     */
    getPriceHistory() {
        try {
            if (typeof localStorage === 'undefined') return [];
            
            const stored = localStorage.getItem('icp_price_history');
            return stored ? JSON.parse(stored) : [];
        } catch (error) {
            return [];
        }
    }
    
    /**
     * Get current ICP price
     */
    getCurrentPrice() {
        return this.currentICPPrice;
    }
    
    /**
     * Calculate USD value from ICP amount
     */
    calculateUSDValue(icpAmount) {
        if (!this.currentICPPrice || !this.currentICPPrice.price) {
            return null;
        }
        
        const icp = typeof icpAmount === 'string' ? parseFloat(icpAmount) : icpAmount;
        const usdValue = icp * this.currentICPPrice.price;
        
        return {
            usd: usdValue,
            price: this.currentICPPrice.price,
            source: this.currentICPPrice.source,
            timestamp: this.currentICPPrice.timestamp
        };
    }

    /**
     * Generate a new 12-word mnemonic phrase
     */
    generateMnemonic() {
        // For demo purposes, we'll generate a mock mnemonic
        // In production, use proper BIP39 library
        const words = [
            'abandon', 'ability', 'able', 'about', 'above', 'absent', 'absorb', 'abstract',
            'absurd', 'abuse', 'access', 'accident', 'account', 'accuse', 'achieve', 'acid',
            'acoustic', 'acquire', 'across', 'action', 'actor', 'actress', 'actual', 'adapt',
            'add', 'addict', 'address', 'adjust', 'admit', 'adult', 'advance', 'advice'
        ];
        
        const mnemonic = [];
        for (let i = 0; i < 12; i++) {
            mnemonic.push(words[Math.floor(Math.random() * words.length)]);
        }
        
        return mnemonic.join(' ');
    }

    /**
     * Validate 12-word mnemonic phrase
     */
    validateMnemonic(mnemonic) {
        if (!mnemonic || typeof mnemonic !== 'string') {
            return { valid: false, error: 'Mnemonic phrase is required' };
        }

        const words = mnemonic.trim().split(/\s+/);
        
        if (words.length !== 12) {
            return { valid: false, error: 'Mnemonic must contain exactly 12 words' };
        }

        // Check for empty words
        if (words.some(word => !word || word.length === 0)) {
            return { valid: false, error: 'All words must be non-empty' };
        }

        // Basic word validation (in production, validate against BIP39 wordlist)
        const validPattern = /^[a-zA-Z]+$/;
        for (const word of words) {
            if (!validPattern.test(word)) {
                return { valid: false, error: `Invalid word: "${word}". Only letters are allowed.` };
            }
            if (word.length < 3 || word.length > 8) {
                return { valid: false, error: `Word "${word}" has invalid length. Words should be 3-8 characters.` };
            }
        }

        return { valid: true };
    }

    /**
     * Create wallet identity from mnemonic
     */
    identityFromMnemonic(mnemonic, accountIndex = 0) {
        const validation = this.validateMnemonic(mnemonic);
        if (!validation.valid) {
            throw new Error(validation.error);
        }

        // Generate deterministic principal from mnemonic
        // In production, use proper cryptographic derivation
        const seed = this.mnemonicToSeed(mnemonic);
        const principal = this.seedToPrincipal(seed, accountIndex);
        const accountId = this.principalToAccountId(principal);

        return {
            principal,
            accountId,
            mnemonic: mnemonic.toLowerCase().trim(),
            accountIndex,
            network: this.network
        };
    }

    /**
     * Convert mnemonic to seed (simplified version)
     */
    mnemonicToSeed(mnemonic) {
        // Simple hash-based seed generation for demo
        // In production, use proper BIP39 seed generation
        const normalized = mnemonic.toLowerCase().trim();
        let hash = 0;
        for (let i = 0; i < normalized.length; i++) {
            const char = normalized.charCodeAt(i);
            hash = ((hash << 5) - hash) + char;
            hash = hash & hash; // Convert to 32-bit integer
        }
        return Math.abs(hash).toString(16).padStart(8, '0');
    }

    /**
     * Convert seed to ICP principal (simplified)
     */
    seedToPrincipal(seed, accountIndex = 0) {
        // Generate deterministic principal from seed + account index
        const combined = seed + accountIndex.toString();
        let hash = 0;
        for (let i = 0; i < combined.length; i++) {
            const char = combined.charCodeAt(i);
            hash = ((hash << 5) - hash) + char;
            hash = hash & hash;
        }
        
        // Generate a mock principal format
        const principalHash = Math.abs(hash).toString(16).padStart(10, '0');
        return `${principalHash.slice(0, 5)}-${principalHash.slice(5, 10)}-cai`;
    }

    /**
     * Convert principal to account ID
     */
    principalToAccountId(principal) {
        // Simple account ID generation for demo
        // In production, use proper ICP account ID derivation
        let hash = 0;
        for (let i = 0; i < principal.length; i++) {
            const char = principal.charCodeAt(i);
            hash = ((hash << 5) - hash) + char;
            hash = hash & hash;
        }
        return Math.abs(hash).toString(16).padStart(64, '0');
    }

    /**
     * Create a new wallet
     */
    async createWallet() {
        await this.initialize();
        
        try {
            const mnemonic = this.generateMnemonic();
            const walletData = this.identityFromMnemonic(mnemonic);
            
            // Get current price for transaction tracking
            const priceAtCreation = this.getCurrentPrice();
            
            const wallet = {
                id: Date.now().toString(),
                name: `Wallet ${this.getStoredWallets().length + 1}`, // Auto-generate name
                mnemonic,
                principal: walletData.principal,
                accountId: walletData.accountId,
                balance: '0',
                felBalance: 1000, // Starting FEL tokens
                accountIndex: walletData.accountIndex,
                created: new Date().toISOString(),
                network: this.network,
                transactions: [],
                type: 'created',
                isDefault: this.getStoredWallets().length === 0, // First wallet becomes default
                priceAtCreation: priceAtCreation // Store price when wallet was created
            };

            // Store wallet
            this.storeWallet(wallet);
            
            return {
                success: true,
                wallet,
                message: 'Wallet created successfully! Please save your mnemonic phrase safely.'
            };
        } catch (error) {
            return {
                success: false,
                error: `Failed to create wallet: ${error.message}`
            };
        }
    }

    /**
     * Recover wallet from mnemonic phrase
     */
    async recoverWallet(mnemonic, accountIndex = 0) {
        await this.initialize();
        
        try {
            const validation = this.validateMnemonic(mnemonic);
            if (!validation.valid) {
                return {
                    success: false,
                    error: validation.error
                };
            }

            const walletData = this.identityFromMnemonic(mnemonic, accountIndex);
            
            // Check if wallet already exists
            const existingWallet = this.getWalletByPrincipal(walletData.principal);
            if (existingWallet) {
                return {
                    success: true,
                    wallet: existingWallet,
                    message: 'Wallet already exists and has been loaded.',
                    existed: true
                };
            }

            // Create recovered wallet
            const wallet = {
                id: Date.now().toString(),
                mnemonic: mnemonic.toLowerCase().trim(),
                principal: walletData.principal,
                accountId: walletData.accountId,
                balance: '0', // Would fetch from ledger in production
                felBalance: 0,
                accountIndex,
                recovered: new Date().toISOString(),
                network: this.network,
                transactions: [],
                type: 'recovered'
            };

            // Store recovered wallet
            this.storeWallet(wallet);
            
            return {
                success: true,
                wallet,
                message: 'Wallet recovered successfully from mnemonic phrase!',
                existed: false
            };
        } catch (error) {
            return {
                success: false,
                error: `Failed to recover wallet: ${error.message}`
            };
        }
    }

    /**
     * Store wallet in local storage (encrypted in production)
     */
    storeWallet(wallet) {
        try {
            const wallets = this.getStoredWallets();
            
            // Remove existing wallet with same principal
            const filtered = wallets.filter(w => w.principal !== wallet.principal);
            filtered.push(wallet);
            
            localStorage.setItem('icp_wallets_v2', JSON.stringify(filtered));
            return wallet;
        } catch (error) {
            throw new Error(`Failed to store wallet: ${error.message}`);
        }
    }

    /**
     * Get all stored wallets
     */
    getStoredWallets() {
        try {
            const stored = localStorage.getItem('icp_wallets_v2');
            return stored ? JSON.parse(stored) : [];
        } catch (error) {
            console.error('Error loading wallets:', error);
            return [];
        }
    }

    /**
     * Get wallet by principal
     */
    getWalletByPrincipal(principal) {
        const wallets = this.getStoredWallets();
        return wallets.find(w => w.principal === principal);
    }

    /**
     * Get wallet by mnemonic
     */
    getWalletByMnemonic(mnemonic) {
        try {
            const normalizedMnemonic = mnemonic.toLowerCase().trim();
            const wallets = this.getStoredWallets();
            return wallets.find(w => w.mnemonic === normalizedMnemonic);
        } catch (error) {
            return null;
        }
    }

    /**
     * Delete wallet
     */
    deleteWallet(principal) {
        try {
            const wallets = this.getStoredWallets();
            const filtered = wallets.filter(w => w.principal !== principal);
            localStorage.setItem('icp_wallets_v2', JSON.stringify(filtered));
            return filtered.length < wallets.length;
        } catch (error) {
            return false;
        }
    }

    /**
     * Export wallet data (for backup)
     */
    exportWallet(principal) {
        const wallet = this.getWalletByPrincipal(principal);
        if (!wallet) {
            return { success: false, error: 'Wallet not found' };
        }

        const exportData = {
            mnemonic: wallet.mnemonic,
            principal: wallet.principal,
            accountId: wallet.accountId,
            accountIndex: wallet.accountIndex,
            network: wallet.network,
            created: wallet.created || wallet.recovered,
            exported: new Date().toISOString()
        };

        return {
            success: true,
            data: exportData,
            json: JSON.stringify(exportData, null, 2)
        };
    }

    /**
     * Import wallet from export data
     */
    async importWallet(exportData) {
        try {
            if (typeof exportData === 'string') {
                exportData = JSON.parse(exportData);
            }

            if (!exportData.mnemonic || !exportData.principal) {
                return {
                    success: false,
                    error: 'Invalid export data: missing mnemonic or principal'
                };
            }

            // Recover from mnemonic
            return await this.recoverWallet(exportData.mnemonic, exportData.accountIndex || 0);
        } catch (error) {
            return {
                success: false,
                error: `Failed to import wallet: ${error.message}`
            };
        }
    }

    /**
     * Generate wallet recovery QR code data
     */
    generateRecoveryQRData(principal) {
        const exportResult = this.exportWallet(principal);
        if (!exportResult.success) {
            return exportResult;
        }

        return {
            success: true,
            qrData: btoa(JSON.stringify(exportResult.data)), // Base64 encoded
            displayData: exportResult.data
        };
    }

    /**
     * Recover wallet from QR code
     */
    async recoverFromQR(qrData) {
        try {
            const decoded = JSON.parse(atob(qrData));
            return await this.importWallet(decoded);
        } catch (error) {
            return {
                success: false,
                error: 'Invalid QR code data'
            };
        }
    }

    /**
     * Utility: Format ICP amount
     */
    static formatICP(e8s) {
        return (Number(e8s) / 100000000).toFixed(8);
    }

    /**
     * Record a transaction with price tracking
     */
    async recordTransaction(walletPrincipal, transactionData) {
        try {
            const wallet = this.getWalletByPrincipal(walletPrincipal);
            if (!wallet) {
                throw new Error('Wallet not found');
            }
            
            // Get price before and after transaction
            const priceBeforeTransaction = this.getCurrentPrice();
            
            // Create transaction record
            const transaction = {
                id: Date.now().toString() + Math.random().toString(36).substr(2, 9),
                type: transactionData.type, // 'deposit', 'withdraw', 'game_purchase', 'game_reward'
                amount: transactionData.amount, // ICP amount in e8s
                description: transactionData.description,
                timestamp: new Date().toISOString(),
                priceData: {
                    priceAtTransaction: priceBeforeTransaction,
                    usdValueAtTransaction: this.calculateUSDValue(ICPWalletRecovery.formatICP(transactionData.amount))
                },
                gameData: transactionData.gameData || null, // For game-related transactions
                status: 'completed'
            };
            
            // Update wallet with transaction
            wallet.transactions = wallet.transactions || [];
            wallet.transactions.push(transaction);
            
            // Update wallet balance if specified
            if (transactionData.newBalance !== undefined) {
                wallet.balance = transactionData.newBalance.toString();
            }
            
            // Store updated wallet
            this.storeWallet(wallet);
            
            return {
                success: true,
                transaction,
                wallet
            };
            
        } catch (error) {
            return {
                success: false,
                error: error.message
            };
        }
    }
    
    /**
     * Get transaction history for wallet with USD values
     */
    getTransactionHistory(walletPrincipal, limit = 50) {
        try {
            const wallet = this.getWalletByPrincipal(walletPrincipal);
            if (!wallet || !wallet.transactions) {
                return [];
            }
            
            // Sort by timestamp (newest first) and limit
            const transactions = wallet.transactions
                .sort((a, b) => new Date(b.timestamp) - new Date(a.timestamp))
                .slice(0, limit);
            
            // Add current USD values for comparison
            return transactions.map(tx => {
                const currentUSDValue = this.calculateUSDValue(ICPWalletRecovery.formatICP(tx.amount));
                
                return {
                    ...tx,
                    currentUSDValue,
                    priceChange: currentUSDValue && tx.priceData?.usdValueAtTransaction ? {
                        priceChangePercent: ((currentUSDValue.price - tx.priceData.priceAtTransaction?.price) / tx.priceData.priceAtTransaction?.price * 100),
                        usdChange: currentUSDValue.usd - tx.priceData.usdValueAtTransaction.usd
                    } : null
                };
            });
        } catch (error) {
            console.error('Error getting transaction history:', error);
            return [];
        }
    }
    
    /**
     * Get portfolio performance
     */
    getPortfolioPerformance(walletPrincipal) {
        try {
            const wallet = this.getWalletByPrincipal(walletPrincipal);
            if (!wallet) {
                return null;
            }
            
            const currentBalance = parseFloat(ICPWalletRecovery.formatICP(wallet.balance));
            const currentUSDValue = this.calculateUSDValue(currentBalance);
            
            const transactions = wallet.transactions || [];
            const deposits = transactions.filter(tx => tx.type === 'deposit');
            const withdrawals = transactions.filter(tx => tx.type === 'withdraw');
            
            // Calculate total invested (deposits) in USD
            const totalInvestedUSD = deposits.reduce((sum, tx) => {
                return sum + (tx.priceData?.usdValueAtTransaction?.usd || 0);
            }, 0);
            
            // Calculate total withdrawn in USD
            const totalWithdrawnUSD = withdrawals.reduce((sum, tx) => {
                return sum + (tx.priceData?.usdValueAtTransaction?.usd || 0);
            }, 0);
            
            const currentPortfolioUSD = currentUSDValue?.usd || 0;
            const totalGainLoss = currentPortfolioUSD + totalWithdrawnUSD - totalInvestedUSD;
            const gainLossPercent = totalInvestedUSD > 0 ? (totalGainLoss / totalInvestedUSD * 100) : 0;
            
            return {
                currentBalance: {
                    icp: currentBalance,
                    usd: currentPortfolioUSD
                },
                totalInvested: {
                    usd: totalInvestedUSD
                },
                totalWithdrawn: {
                    usd: totalWithdrawnUSD
                },
                performance: {
                    totalGainLoss: totalGainLoss,
                    gainLossPercent: gainLossPercent,
                    status: totalGainLoss >= 0 ? 'profit' : 'loss'
                },
                currentPrice: this.getCurrentPrice()
            };
        } catch (error) {
            console.error('Error calculating portfolio performance:', error);
            return null;
        }
    }
    
    /**
     * Update wallet balance and record transaction
     */
    async updateWalletBalanceWithTransaction(walletPrincipal, newBalance, transactionType, description, gameData = null) {
        try {
            const wallet = this.getWalletByPrincipal(walletPrincipal);
            if (!wallet) {
                throw new Error('Wallet not found');
            }
            
            const oldBalance = parseInt(wallet.balance) || 0;
            const balanceChange = newBalance - oldBalance;
            
            // Record the transaction
            const transactionResult = await this.recordTransaction(walletPrincipal, {
                type: transactionType,
                amount: Math.abs(balanceChange),
                description: description,
                newBalance: newBalance,
                gameData: gameData
            });
            
            return transactionResult;
            
        } catch (error) {
            return {
                success: false,
                error: error.message
            };
        }
    }
    
    /**
     * Utility: Format ICP amount
     */
    static formatICP(e8s) {
        return (Number(e8s) / 100000000).toFixed(8);
    }
    
    /**
     * Utility: Convert ICP to e8s
     */
    static icpToE8s(icp) {
        return Math.floor(Number(icp) * 100000000);
    }
}

// Make available globally for browser usage
if (typeof window !== 'undefined') {
    window.ICPWalletRecovery = ICPWalletRecovery;
}

// Export for Node.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = ICPWalletRecovery;
}