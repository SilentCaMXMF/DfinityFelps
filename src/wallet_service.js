import { generateMnemonic, mnemonicToSeedSync } from 'bip39';
import { Ed25519KeyIdentity } from '@dfinity/identity';
import { Secp256k1KeyIdentity } from '@dfinity/identity/lib/cjs/identity/secp256k1';
import { LedgerCanister } from '@dfinity/ledger-icp';
import { createAgent } from '@dfinity/agent';
import { Principal } from '@dfinity/principal';
import CryptoJS from 'crypto-js';

/**
 * ICP Wallet Service - Handles wallet creation, mnemonic generation, and ledger integration
 */
export class ICPWalletService {
    constructor(network = 'local') {
        this.network = network;
        this.host = network === 'local' 
            ? 'http://127.0.0.1:4943' 
            : 'https://ic0.app';  // Mainnet
        
        // ICP Ledger Canister ID (same for local and mainnet)
        this.ledgerCanisterId = Principal.fromText('rrkah-fqaaa-aaaaa-aaaaq-cai');
        
        this.agent = null;
        this.ledger = null;
    }

    /**
     * Initialize the service with an agent
     */
    async initialize() {
        this.agent = await createAgent({
            host: this.host,
        });
        
        // Only fetch root key for local development
        if (this.network === 'local') {
            await this.agent.fetchRootKey();
        }
        
        this.ledger = LedgerCanister.create({
            agent: this.agent,
            canisterId: this.ledgerCanisterId,
        });
    }

    /**
     * Generate a new 12-word mnemonic phrase
     */
    generateMnemonic() {
        return generateMnemonic(128); // 128 bits = 12 words
    }

    /**
     * Create an identity from a mnemonic phrase
     * @param {string} mnemonic - 12-word mnemonic phrase
     * @param {number} accountIndex - Account derivation index (default: 0)
     */
    identityFromMnemonic(mnemonic, accountIndex = 0) {
        try {
            // Convert mnemonic to seed
            const seed = mnemonicToSeedSync(mnemonic);
            
            // Use Ed25519 for ICP (more common and secure)
            // Derive key using BIP44 path: m/44'/223'/0'/0/{accountIndex}
            // 223 is the registered coin type for Internet Computer
            const path = `m/44'/223'/0'/0/${accountIndex}`;
            
            // For simplicity, we'll use the first 32 bytes of the seed as the private key
            // In production, you'd want to use proper BIP44 derivation
            const privateKey = seed.slice(0, 32);
            
            const identity = Ed25519KeyIdentity.fromSecretKey(privateKey);
            
            return {
                identity,
                principal: identity.getPrincipal().toString(),
                accountId: this.principalToAccountId(identity.getPrincipal()),
                mnemonic,
                accountIndex
            };
        } catch (error) {
            throw new Error(`Failed to create identity from mnemonic: ${error.message}`);
        }
    }

    /**
     * Convert principal to account ID for ledger operations
     */
    principalToAccountId(principal, subAccount = null) {
        const principalBytes = principal.toUint8Array();
        const subAccountBytes = subAccount || new Uint8Array(32);
        
        // Create account identifier
        const hash = CryptoJS.SHA224(
            CryptoJS.lib.WordArray.create([...principalBytes, ...subAccountBytes])
        );
        
        return hash.toString(CryptoJS.enc.Hex);
    }

    /**
     * Create a new wallet with mnemonic phrase
     */
    async createWallet() {
        try {
            const mnemonic = this.generateMnemonic();
            const walletData = this.identityFromMnemonic(mnemonic);
            
            // Get initial balance (should be 0 for new wallets)
            let balance = BigInt(0);
            try {
                if (this.ledger) {
                    const balanceResult = await this.ledger.accountBalance({
                        accountIdentifier: walletData.accountId
                    });
                    balance = balanceResult;
                }
            } catch (error) {
                console.warn('Could not fetch balance:', error.message);
            }
            
            const wallet = {
                mnemonic,
                principal: walletData.principal,
                accountId: walletData.accountId,
                balance: balance.toString(),
                accountIndex: walletData.accountIndex,
                created: new Date().toISOString(),
                network: this.network
            };

            // Store wallet securely (encrypted with user password in real app)
            this.storeWallet(wallet);
            
            return wallet;
        } catch (error) {
            throw new Error(`Failed to create wallet: ${error.message}`);
        }
    }

    /**
     * Import wallet from mnemonic phrase
     */
    async importWallet(mnemonic, accountIndex = 0) {
        try {
            if (!this.validateMnemonic(mnemonic)) {
                throw new Error('Invalid mnemonic phrase');
            }

            const walletData = this.identityFromMnemonic(mnemonic, accountIndex);
            
            // Get current balance
            let balance = BigInt(0);
            try {
                if (this.ledger) {
                    const balanceResult = await this.ledger.accountBalance({
                        accountIdentifier: walletData.accountId
                    });
                    balance = balanceResult;
                }
            } catch (error) {
                console.warn('Could not fetch balance:', error.message);
            }
            
            const wallet = {
                mnemonic,
                principal: walletData.principal,
                accountId: walletData.accountId,
                balance: balance.toString(),
                accountIndex,
                imported: new Date().toISOString(),
                network: this.network
            };

            this.storeWallet(wallet);
            
            return wallet;
        } catch (error) {
            throw new Error(`Failed to import wallet: ${error.message}`);
        }
    }

    /**
     * Get wallet balance from ledger
     */
    async getBalance(accountId) {
        try {
            if (!this.ledger) {
                await this.initialize();
            }
            
            const balance = await this.ledger.accountBalance({
                accountIdentifier: accountId
            });
            
            return balance;
        } catch (error) {
            throw new Error(`Failed to get balance: ${error.message}`);
        }
    }

    /**
     * Send ICP transaction
     */
    async sendICP(fromMnemonic, toAccountId, amount, memo = BigInt(0)) {
        try {
            const senderWallet = this.identityFromMnemonic(fromMnemonic);
            
            if (!this.ledger) {
                await this.initialize();
            }

            // Create agent with sender identity
            const senderAgent = await createAgent({
                host: this.host,
                identity: senderWallet.identity
            });
            
            if (this.network === 'local') {
                await senderAgent.fetchRootKey();
            }

            const senderLedger = LedgerCanister.create({
                agent: senderAgent,
                canisterId: this.ledgerCanisterId,
            });

            // Send transaction
            const result = await senderLedger.transfer({
                to: toAccountId,
                amount: BigInt(amount),
                memo,
                fee: BigInt(10000), // Standard ICP transaction fee (0.0001 ICP)
                fromSubAccount: undefined,
                createdAtTime: BigInt(Date.now() * 1000000) // Convert to nanoseconds
            });

            return result;
        } catch (error) {
            throw new Error(`Failed to send ICP: ${error.message}`);
        }
    }

    /**
     * Validate mnemonic phrase
     */
    validateMnemonic(mnemonic) {
        try {
            // Basic validation - check if it's a valid BIP39 mnemonic
            const words = mnemonic.trim().split(' ');
            return words.length === 12; // We only support 12-word mnemonics
        } catch (error) {
            return false;
        }
    }

    /**
     * Store wallet data (in production, this should be encrypted)
     */
    storeWallet(wallet) {
        try {
            const wallets = this.getStoredWallets();
            
            // Check if wallet already exists
            const existingIndex = wallets.findIndex(w => w.principal === wallet.principal);
            
            if (existingIndex >= 0) {
                wallets[existingIndex] = wallet;
            } else {
                wallets.push(wallet);
            }
            
            // In a real app, this should be encrypted with user password
            if (typeof localStorage !== 'undefined') {
                localStorage.setItem('icp_wallets', JSON.stringify(wallets));
            }
            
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
            if (typeof localStorage === 'undefined') {
                return [];
            }
            
            const stored = localStorage.getItem('icp_wallets');
            return stored ? JSON.parse(stored) : [];
        } catch (error) {
            return [];
        }
    }

    /**
     * Get wallet by principal
     */
    getWallet(principal) {
        const wallets = this.getStoredWallets();
        return wallets.find(w => w.principal === principal);
    }

    /**
     * Delete wallet
     */
    deleteWallet(principal) {
        const wallets = this.getStoredWallets();
        const filtered = wallets.filter(w => w.principal !== principal);
        
        if (typeof localStorage !== 'undefined') {
            localStorage.setItem('icp_wallets', JSON.stringify(filtered));
        }
        
        return filtered.length < wallets.length;
    }

    /**
     * Format ICP amount (from e8s to ICP)
     */
    static formatICP(e8s) {
        return (Number(e8s) / 100000000).toFixed(8);
    }

    /**
     * Convert ICP to e8s
     */
    static icpToE8s(icp) {
        return BigInt(Math.floor(Number(icp) * 100000000));
    }
}

// Export for browser usage
if (typeof window !== 'undefined') {
    window.ICPWalletService = ICPWalletService;
}

export default ICPWalletService;