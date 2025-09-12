/**
 * Game-Wallet Bridge Service
 * Direct communication between DfinyFelps game and wallet app
 * Handles real ICP ledger integration, deposits, withdrawals, and balance sync
 */

class GameWalletBridge {
    constructor() {
        this.icpLedger = null;
        this.walletService = null;
        this.gameAppWindow = null;
        this.walletAppWindow = null;
        this.syncInterval = null;
        this.syncFrequency = 30000; // 30 seconds
        
        this.initializeBridge();
    }
    
    async initializeBridge() {
        try {
            // Initialize ICP Ledger Service
            this.icpLedger = new ICPLedgerService('local');
            
            // Initialize Wallet Recovery Service
            this.walletService = new ICPWalletRecovery('local');
            await this.walletService.initialize();
            
            // Set up cross-window communication
            this.setupCommunication();
            
            // Start balance synchronization
            this.startBalanceSync();
            
            console.log('Game-Wallet Bridge initialized successfully');
        } catch (error) {
            console.error('Failed to initialize Game-Wallet Bridge:', error);
        }
    }
    
    setupCommunication() {
        // Listen for messages from other windows
        window.addEventListener('message', this.handleMessage.bind(this));
        
        // Register bridge in global scope
        window.gameWalletBridge = this;
    }
    
    handleMessage(event) {
        // Security check - only accept messages from same origin
        if (event.origin !== window.location.origin) return;
        
        const { type, data, source } = event.data;
        
        switch (type) {
            case 'WALLET_BALANCE_REQUEST':
                this.handleBalanceRequest(data, source);
                break;
            case 'WALLET_TRANSFER_REQUEST':
                this.handleTransferRequest(data, source);
                break;
            case 'GAME_PURCHASE_REQUEST':
                this.handleGamePurchaseRequest(data, source);
                break;
            case 'WALLET_LIST_REQUEST':
                this.handleWalletListRequest(data, source);
                break;
            case 'BALANCE_UPDATE':
                this.handleBalanceUpdate(data);
                break;
            default:
                console.log('Unknown message type:', type);
        }
    }
    
    async handleBalanceRequest(data, source) {
        try {
            const { principal, accountId } = data;
            
            if (!accountId) {
                const derivedAccountId = this.icpLedger.principalToAccountId(principal);
                if (!derivedAccountId) {
                    this.sendMessage(source, 'BALANCE_RESPONSE', {
                        success: false,
                        error: 'Invalid principal or account ID'
                    });
                    return;
                }
            }
            
            // Get real balance from ledger
            const balance = await this.icpLedger.getBalance(accountId || this.icpLedger.principalToAccountId(principal));
            
            // Update wallet service with real balance
            const wallet = this.walletService.getWalletByPrincipal(principal);
            if (wallet) {
                wallet.balance = balance.toString();
                wallet.lastBalanceCheck = new Date().toISOString();
                this.walletService.storeWallet(wallet);
            }
            
            this.sendMessage(source, 'BALANCE_RESPONSE', {
                success: true,
                principal,
                balance,
                balanceICP: this.icpLedger.formatICP(balance),
                timestamp: new Date().toISOString()
            });
            
        } catch (error) {
            this.sendMessage(source, 'BALANCE_RESPONSE', {
                success: false,
                error: error.message
            });
        }
    }
    
    async handleTransferRequest(data, source) {
        try {
            const { fromPrincipal, toPrincipal, amount, memo } = data;
            
            // Convert principals to account IDs
            const fromAccountId = this.icpLedger.principalToAccountId(fromPrincipal);
            const toAccountId = this.icpLedger.principalToAccountId(toPrincipal);
            
            if (!fromAccountId || !toAccountId) {
                this.sendMessage(source, 'TRANSFER_RESPONSE', {
                    success: false,
                    error: 'Invalid principal addresses'
                });
                return;
            }
            
            // Execute transfer via ledger
            const result = await this.icpLedger.transfer(
                fromPrincipal,
                fromAccountId,
                toAccountId,
                this.icpLedger.icpToE8s(amount),
                memo
            );
            
            // Record transaction in both wallets
            if (result.success) {
                await this.recordTransferInWallets(fromPrincipal, toPrincipal, amount, result);
            }
            
            this.sendMessage(source, 'TRANSFER_RESPONSE', result);
            
        } catch (error) {
            this.sendMessage(source, 'TRANSFER_RESPONSE', {
                success: false,
                error: error.message
            });
        }
    }
    
    async handleGamePurchaseRequest(data, source) {
        try {
            const { playerPrincipal, itemType, itemDetails, cost } = data;
            
            // Validate purchase
            const wallet = this.walletService.getWalletByPrincipal(playerPrincipal);
            if (!wallet) {
                this.sendMessage(source, 'PURCHASE_RESPONSE', {
                    success: false,
                    error: 'Wallet not found'
                });
                return;
            }
            
            // Check real balance from ledger
            const accountId = this.icpLedger.principalToAccountId(playerPrincipal);
            const currentBalance = await this.icpLedger.getBalance(accountId);
            const costE8s = this.icpLedger.icpToE8s(cost);
            
            if (currentBalance < costE8s) {
                this.sendMessage(source, 'PURCHASE_RESPONSE', {
                    success: false,
                    error: 'Insufficient ICP balance',
                    required: cost,
                    available: this.icpLedger.formatICP(currentBalance)
                });
                return;
            }
            
            // For game purchases, we simulate the transfer to a game treasury account
            const gameTreasuryPrincipal = 'uxrrr-q7777-77774-qaaaq-cai'; // Game canister
            const transferResult = await this.icpLedger.transfer(
                playerPrincipal,
                accountId,
                this.icpLedger.principalToAccountId(gameTreasuryPrincipal),
                costE8s,
                this.generateGameMemo(itemType)
            );
            
            if (transferResult.success) {
                // Record game purchase transaction
                await this.walletService.updateWalletBalanceWithTransaction(
                    playerPrincipal,
                    currentBalance - costE8s,
                    'game_purchase',
                    `Purchased ${itemType}: ${itemDetails.name || 'Unknown'}`,
                    {
                        itemType,
                        itemDetails,
                        costICP: cost,
                        blockIndex: transferResult.blockIndex,
                        transactionFee: transferResult.transactionFee
                    }
                );
            }
            
            this.sendMessage(source, 'PURCHASE_RESPONSE', {
                success: transferResult.success,
                blockIndex: transferResult.blockIndex,
                transactionFee: transferResult.transactionFee,
                newBalance: this.icpLedger.formatICP(currentBalance - costE8s),
                message: transferResult.message,
                error: transferResult.error
            });
            
        } catch (error) {
            this.sendMessage(source, 'PURCHASE_RESPONSE', {
                success: false,
                error: error.message
            });
        }
    }
    
    async handleWalletListRequest(data, source) {
        try {
            const wallets = this.walletService.getStoredWallets();
            const walletsWithRealBalances = [];
            
            // Get real balances for all wallets
            for (const wallet of wallets) {
                const accountId = this.icpLedger.principalToAccountId(wallet.principal);
                const realBalance = await this.icpLedger.getBalance(accountId);
                
                walletsWithRealBalances.push({
                    ...wallet,
                    realBalance,
                    realBalanceICP: this.icpLedger.formatICP(realBalance),
                    lastBalanceCheck: new Date().toISOString()
                });
            }
            
            this.sendMessage(source, 'WALLET_LIST_RESPONSE', {
                success: true,
                wallets: walletsWithRealBalances
            });
            
        } catch (error) {
            this.sendMessage(source, 'WALLET_LIST_RESPONSE', {
                success: false,
                error: error.message
            });
        }
    }
    
    async handleBalanceUpdate(data) {
        // Broadcast balance updates to all connected windows
        this.broadcastToAll('BALANCE_UPDATED', data);
    }
    
    sendMessage(targetWindow, type, data) {
        if (targetWindow && typeof targetWindow.postMessage === 'function') {
            targetWindow.postMessage({
                type,
                data,
                source: 'bridge',
                timestamp: new Date().toISOString()
            }, window.location.origin);
        }
    }
    
    broadcastToAll(type, data) {
        // Broadcast to all known windows
        [this.gameAppWindow, this.walletAppWindow].forEach(win => {
            if (win && !win.closed) {
                this.sendMessage(win, type, data);
            }
        });
    }
    
    startBalanceSync() {
        this.syncInterval = setInterval(async () => {
            await this.syncAllWalletBalances();
        }, this.syncFrequency);
    }
    
    async syncAllWalletBalances() {
        try {
            const wallets = this.walletService.getStoredWallets();
            
            for (const wallet of wallets) {
                const accountId = this.icpLedger.principalToAccountId(wallet.principal);
                const realBalance = await this.icpLedger.getBalance(accountId);
                
                // Update wallet if balance changed significantly
                const oldBalance = parseInt(wallet.balance) || 0;
                const balanceDiff = Math.abs(realBalance - oldBalance);
                
                if (balanceDiff > 1000) { // Only update if difference > 0.00001 ICP
                    wallet.balance = realBalance.toString();
                    wallet.lastBalanceCheck = new Date().toISOString();
                    this.walletService.storeWallet(wallet);
                    
                    // Broadcast balance update
                    this.broadcastToAll('BALANCE_SYNC_UPDATE', {
                        principal: wallet.principal,
                        oldBalance: this.icpLedger.formatICP(oldBalance),
                        newBalance: this.icpLedger.formatICP(realBalance),
                        timestamp: new Date().toISOString()
                    });
                }
            }
            
        } catch (error) {
            console.error('Error during balance sync:', error);
        }
    }
    
    async recordTransferInWallets(fromPrincipal, toPrincipal, amount, transferResult) {
        try {
            const amountE8s = this.icpLedger.icpToE8s(amount);
            
            // Record in sender wallet
            const fromWallet = this.walletService.getWalletByPrincipal(fromPrincipal);
            if (fromWallet) {
                const newFromBalance = parseInt(fromWallet.balance) - amountE8s - transferResult.transactionFee;
                await this.walletService.updateWalletBalanceWithTransaction(
                    fromPrincipal,
                    newFromBalance,
                    'transfer_sent',
                    `Sent ${amount} ICP to ${toPrincipal.substring(0, 8)}...`,
                    {
                        recipientPrincipal: toPrincipal,
                        blockIndex: transferResult.blockIndex,
                        transactionFee: transferResult.transactionFee
                    }
                );
            }
            
            // Record in recipient wallet (if it exists in our system)
            const toWallet = this.walletService.getWalletByPrincipal(toPrincipal);
            if (toWallet) {
                const newToBalance = parseInt(toWallet.balance) + amountE8s;
                await this.walletService.updateWalletBalanceWithTransaction(
                    toPrincipal,
                    newToBalance,
                    'transfer_received',
                    `Received ${amount} ICP from ${fromPrincipal.substring(0, 8)}...`,
                    {
                        senderPrincipal: fromPrincipal,
                        blockIndex: transferResult.blockIndex
                    }
                );
            }
            
        } catch (error) {
            console.error('Error recording transfer in wallets:', error);
        }
    }
    
    generateGameMemo(itemType) {
        // Generate memo for game transactions
        const memos = {
            'pet': 1000,
            'battle_entry': 2000,
            'quest_reward': 3000,
            'marketplace': 4000
        };
        return memos[itemType] || 9999;
    }
    
    // Public API methods
    
    /**
     * Connect game app window
     */
    connectGameApp(windowRef) {
        this.gameAppWindow = windowRef;
        console.log('Game app connected to bridge');
    }
    
    /**
     * Connect wallet app window
     */
    connectWalletApp(windowRef) {
        this.walletAppWindow = windowRef;
        console.log('Wallet app connected to bridge');
    }
    
    /**
     * Request balance for a principal
     */
    async requestBalance(principal) {
        const accountId = this.icpLedger.principalToAccountId(principal);
        return await this.icpLedger.getBalance(accountId);
    }
    
    /**
     * Execute game purchase
     */
    async executeGamePurchase(playerPrincipal, itemType, itemDetails, cost) {
        return new Promise((resolve) => {
            const requestData = { playerPrincipal, itemType, itemDetails, cost };
            this.handleGamePurchaseRequest(requestData, { postMessage: (msg) => resolve(msg.data) });
        });
    }
    
    /**
     * Get all wallets with real balances
     */
    async getAllWalletsWithBalances() {
        return new Promise((resolve) => {
            this.handleWalletListRequest({}, { postMessage: (msg) => resolve(msg.data) });
        });
    }
    
    /**
     * Get network status
     */
    getNetworkStatus() {
        return {
            ledger: this.icpLedger?.getNetworkStatus(),
            wallet: {
                walletsCount: this.walletService?.getStoredWallets().length || 0,
                syncRunning: !!this.syncInterval
            },
            bridge: {
                gameConnected: !!this.gameAppWindow,
                walletConnected: !!this.walletAppWindow,
                syncFrequency: this.syncFrequency
            }
        };
    }
    
    /**
     * Stop bridge services
     */
    stop() {
        if (this.syncInterval) {
            clearInterval(this.syncInterval);
            this.syncInterval = null;
        }
        
        window.removeEventListener('message', this.handleMessage);
        console.log('Game-Wallet Bridge stopped');
    }
}

// Initialize bridge when loaded
if (typeof window !== 'undefined') {
    window.GameWalletBridge = GameWalletBridge;
    
    // Auto-initialize if services are available
    document.addEventListener('DOMContentLoaded', () => {
        if (window.ICPLedgerService && window.ICPWalletRecovery) {
            window.gameWalletBridge = new GameWalletBridge();
        }
    });
}

// Export for Node.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = GameWalletBridge;
}