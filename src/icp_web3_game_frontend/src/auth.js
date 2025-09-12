import { AuthClient } from "@dfinity/auth-client";
import { HttpAgent } from "@dfinity/agent";
import { Principal } from "@dfinity/principal";

class ICPAuth {
  constructor() {
    this.authClient = null;
    this.identity = null;
    this.principal = null;
    this.agent = null;
    this.isAuthenticated = false;
    this.walletType = null; // 'internet-identity', 'plug', 'stoic', etc.
    
    this.init();
  }

  async init() {
    try {
      this.authClient = await AuthClient.create({
        idleOptions: {
          idleTimeout: 1000 * 60 * 30, // 30 minutes
          disableDefaultIdleCallback: true,
        },
      });
      
      // Check if already authenticated
      if (await this.authClient.isAuthenticated()) {
        await this.handleAuthenticated();
      }
    } catch (error) {
      console.error("Auth initialization failed:", error);
    }
  }

  async handleAuthenticated() {
    this.identity = this.authClient.getIdentity();
    this.principal = this.identity.getPrincipal();
    this.isAuthenticated = true;
    
    // Create agent with authenticated identity
    this.agent = new HttpAgent({
      identity: this.identity,
      host: process.env.DFX_NETWORK === "local" ? "http://127.0.0.1:4943" : "https://ic0.app",
    });
    
    // Fetch root key for local development
    if (process.env.DFX_NETWORK === "local") {
      await this.agent.fetchRootKey();
    }
  }

  // Internet Identity login
  async loginInternetIdentity() {
    try {
      const identityProvider = process.env.DFX_NETWORK === "local" 
        ? `http://127.0.0.1:4943/?canister=${process.env.CANISTER_ID_INTERNET_IDENTITY}` 
        : "https://identity.ic0.app";

      await this.authClient.login({
        identityProvider,
        maxTimeToLive: BigInt(7 * 24 * 60 * 60 * 1000 * 1000 * 1000), // 7 days
        onSuccess: async () => {
          await this.handleAuthenticated();
          this.walletType = 'internet-identity';
        },
        onError: (error) => {
          console.error("Internet Identity login failed:", error);
          throw new Error("Internet Identity login failed");
        },
      });
    } catch (error) {
      console.error("Login error:", error);
      throw error;
    }
  }

  // Plug Wallet login
  async loginPlug() {
    try {
      if (!window.ic || !window.ic.plug) {
        throw new Error("Plug wallet not installed. Please install the Plug browser extension.");
      }

      const whitelist = [
        process.env.CANISTER_ID_ICP_WEB3_GAME_BACKEND,
        process.env.CANISTER_ID_MARKETPLACE_BACKEND,
      ].filter(Boolean);

      const isConnected = await window.ic.plug.requestConnect({
        whitelist,
        host: process.env.DFX_NETWORK === "local" ? "http://127.0.0.1:4943" : "https://ic0.app",
      });

      if (isConnected) {
        this.principal = await window.ic.plug.getPrincipal();
        this.agent = window.ic.plug.agent;
        this.isAuthenticated = true;
        this.walletType = 'plug';
      } else {
        throw new Error("Plug connection failed");
      }
    } catch (error) {
      console.error("Plug login error:", error);
      throw error;
    }
  }

  // Stoic Wallet login
  async loginStoic() {
    try {
      if (!window.ic || !window.ic.stoic) {
        throw new Error("Stoic wallet not installed. Please install Stoic wallet.");
      }

      const isConnected = await window.ic.stoic.connect();
      
      if (isConnected) {
        this.principal = await window.ic.stoic.getPrincipal();
        this.agent = window.ic.stoic.agent;
        this.isAuthenticated = true;
        this.walletType = 'stoic';
      } else {
        throw new Error("Stoic connection failed");
      }
    } catch (error) {
      console.error("Stoic login error:", error);
      throw error;
    }
  }

  // Get ICP balance (for display purposes)
  async getICPBalance() {
    try {
      if (!this.isAuthenticated || !this.principal) {
        return 0;
      }

      // This would typically involve calling the ICP ledger canister
      // For now, we'll return a placeholder
      // In a real implementation, you'd use the @dfinity/ledger-icp package
      
      if (this.walletType === 'plug' && window.ic.plug) {
        const balance = await window.ic.plug.requestBalance();
        return balance[0]?.amount || 0;
      }
      
      // For other wallets, you'd implement ledger canister calls
      return 0;
    } catch (error) {
      console.error("Failed to get ICP balance:", error);
      return 0;
    }
  }

  // Transfer ICP tokens (for game purchases)
  async transferICP(to, amount) {
    try {
      if (!this.isAuthenticated) {
        throw new Error("Not authenticated");
      }

      if (this.walletType === 'plug' && window.ic.plug) {
        const params = {
          to: to.toString(),
          amount: Math.floor(amount * 100000000), // Convert to e8s (ICP's smallest unit)
          opts: {
            fee: 10000, // 0.0001 ICP fee
            memo: 0,
            from_subaccount: 0,
            created_at_time: [],
          },
        };

        const result = await window.ic.plug.requestTransfer(params);
        return result;
      }

      // For other wallets, implement using ledger canister
      throw new Error("Transfer not implemented for this wallet type");
    } catch (error) {
      console.error("ICP transfer failed:", error);
      throw error;
    }
  }

  // Logout
  async logout() {
    try {
      if (this.authClient) {
        await this.authClient.logout();
      }
      
      // Clear wallet connections
      if (this.walletType === 'plug' && window.ic.plug) {
        await window.ic.plug.disconnect();
      }
      
      if (this.walletType === 'stoic' && window.ic.stoic) {
        await window.ic.stoic.disconnect();
      }
      
      this.identity = null;
      this.principal = null;
      this.agent = null;
      this.isAuthenticated = false;
      this.walletType = null;
    } catch (error) {
      console.error("Logout error:", error);
    }
  }

  // Get user principal as string
  getPrincipalText() {
    return this.principal ? this.principal.toString() : null;
  }

  // Get abbreviated principal for display
  getAbbreviatedPrincipal() {
    const principalText = this.getPrincipalText();
    if (!principalText) return null;
    
    return principalText.length > 20 
      ? `${principalText.slice(0, 8)}...${principalText.slice(-8)}`
      : principalText;
  }

  // Check if specific wallet is available
  isWalletAvailable(walletType) {
    switch (walletType) {
      case 'plug':
        return !!(window.ic && window.ic.plug);
      case 'stoic':
        return !!(window.ic && window.ic.stoic);
      case 'internet-identity':
        return true; // Always available
      default:
        return false;
    }
  }

  // Get available wallets
  getAvailableWallets() {
    const wallets = [];
    
    wallets.push({
      type: 'internet-identity',
      name: 'Internet Identity',
      icon: '🆔',
      available: true,
    });

    if (this.isWalletAvailable('plug')) {
      wallets.push({
        type: 'plug',
        name: 'Plug Wallet',
        icon: '🔌',
        available: true,
      });
    }

    if (this.isWalletAvailable('stoic')) {
      wallets.push({
        type: 'stoic',
        name: 'Stoic Wallet',
        icon: '⚡',
        available: true,
      });
    }

    return wallets;
  }
}

// Create singleton instance
export const icpAuth = new ICPAuth();
export default icpAuth;