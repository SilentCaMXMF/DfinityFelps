import { html, render } from 'lit-html';
import { icp_web3_game_backend } from 'declarations/icp_web3_game_backend';
import { marketplace_backend } from 'declarations/marketplace_backend';
import icpAuth from './auth.js';
import './styles.css';

class CryptoPetApp {
  constructor() {
    this.currentScreen = 'welcome';
    this.player = null;
    this.pets = [];
    this.selectedPet = null;
    this.gameStats = null;
    this.loading = false;
    this.error = null;
    
    // Wallet authentication state
    this.isAuthenticated = false;
    this.userPrincipal = null;
    this.walletType = null;
    this.icpBalance = 0;
    this.availableWallets = [];
    
    // Marketplace data
    this.marketplaceBalance = 0;
    this.activeListings = [];
    this.userListings = [];
    this.marketStats = null;
    this.recentTrades = [];
    this.selectedTab = 'buy'; // buy, sell, history
    
    this.init();
  }

  async init() {
    try {
      // Register service worker for PWA
      if ('serviceWorker' in navigator) {
        navigator.serviceWorker.register('/sw.js');
      }
      
      // Check available wallets
      this.availableWallets = icpAuth.getAvailableWallets();
      
      // Wait for auth initialization
      await new Promise(resolve => {
        const checkAuth = () => {
          if (icpAuth.isAuthenticated !== undefined) {
            resolve();
          } else {
            setTimeout(checkAuth, 100);
          }
        };
        checkAuth();
      });
      
      await this.updateAuthState();
      await this.loadGameStats();
      
      if (this.isAuthenticated) {
        await this.initializePlayer();
      }
    } catch (error) {
      console.error('Init error:', error);
      this.error = error.message;
    }
    this.render();
  }

  async updateAuthState() {
    this.isAuthenticated = icpAuth.isAuthenticated;
    this.userPrincipal = icpAuth.getPrincipalText();
    this.walletType = icpAuth.walletType;
    
    if (this.isAuthenticated) {
      try {
        this.icpBalance = await icpAuth.getICPBalance();
      } catch (error) {
        console.error('Failed to get ICP balance:', error);
      }
    }
  }

  async initializePlayer() {
    try {
      const result = await icp_web3_game_backend.initializePlayer();
      if ('ok' in result) {
        this.player = result.ok;
        this.currentScreen = 'dashboard';
        await this.loadPlayerPets();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      console.error('Failed to initialize player:', error);
      this.showError('Failed to initialize player account');
    }
  }

  async loadGameStats() {
    try {
      this.gameStats = await icp_web3_game_backend.getGameStats();
    } catch (error) {
      console.error('Failed to load game stats:', error);
    }
  }

  async loadPlayerPets() {
    try {
      this.pets = await icp_web3_game_backend.getPlayerPets();
    } catch (error) {
      console.error('Failed to load pets:', error);
    }
  }

  async loadMarketplaceData() {
    try {
      const [balance, listings, userListings, marketStats, trades] = await Promise.all([
        marketplace_backend.getUserBalance(),
        marketplace_backend.getActiveListings(),
        marketplace_backend.getUserListings(),
        marketplace_backend.getMarketStats(),
        marketplace_backend.getRecentTrades(10)
      ]);
      
      this.marketplaceBalance = balance;
      this.activeListings = listings;
      this.userListings = userListings;
      this.marketStats = marketStats;
      this.recentTrades = trades;
    } catch (error) {
      console.error('Failed to load marketplace data:', error);
    }
  }

  setLoading(loading) {
    this.loading = loading;
    this.render();
  }

  showError(message) {
    this.error = message;
    setTimeout(() => {
      this.error = null;
      this.render();
    }, 3000);
    this.render();
  }

  async handleRegisterPlayer(event) {
    event.preventDefault();
    const username = document.getElementById('username').value.trim();
    
    if (!username) {
      this.showError('Please enter a username');
      return;
    }

    this.setLoading(true);
    try {
      const result = await icp_web3_game_backend.registerPlayer(username);
      if ('ok' in result) {
        await this.checkPlayerRegistration();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleAdoptPet(event) {
    event.preventDefault();
    const petName = document.getElementById('petName').value.trim();
    const petType = document.getElementById('petType').value;
    
    if (!petName) {
      this.showError('Please enter a pet name');
      return;
    }

    this.setLoading(true);
    try {
      const result = await icp_web3_game_backend.adoptPet(petName, { [petType]: null });
      if ('ok' in result) {
        await this.checkPlayerRegistration();
        await this.loadPlayerPets();
        this.currentScreen = 'dashboard';
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleFeedPet(petId) {
    this.setLoading(true);
    try {
      const result = await icp_web3_game_backend.feedPet(petId);
      if ('ok' in result) {
        await this.checkPlayerRegistration();
        await this.loadPlayerPets();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleBattle(attackerPetId, defenderPetId) {
    this.setLoading(true);
    try {
      const result = await icp_web3_game_backend.battle(attackerPetId, defenderPetId);
      if ('ok' in result) {
        const battleResult = result.ok;
        alert(`Battle Result: ${battleResult.winner === this.player.principal ? 'You Won!' : 'You Lost!'} Exp: ${battleResult.experienceGained}, Coins: ${battleResult.coinsWon}`);
        await this.checkPlayerRegistration();
        await this.loadPlayerPets();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleDepositCoins(amount) {
    this.setLoading(true);
    try {
      const result = await marketplace_backend.depositCoins(amount);
      if ('ok' in result) {
        await this.loadMarketplaceData();
        await this.checkPlayerRegistration();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleWithdrawCoins(amount) {
    this.setLoading(true);
    try {
      const result = await marketplace_backend.withdrawCoins(amount);
      if ('ok' in result) {
        await this.loadMarketplaceData();
        await this.checkPlayerRegistration();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleListPet(pet, price) {
    this.setLoading(true);
    try {
      const petData = {
        id: pet.id,
        name: pet.name,
        petType: pet.petType,
        level: pet.level,
        experience: pet.experience,
        health: pet.health,
        maxHealth: pet.maxHealth,
        attack: pet.attack,
        defense: pet.defense,
        rarity: 'Common' // You might want to add rarity to your pet system
      };
      
      const result = await marketplace_backend.listPet(petData, price);
      if ('ok' in result) {
        await this.loadMarketplaceData();
        this.currentScreen = 'marketplace';
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleBuyAsset(listingId) {
    this.setLoading(true);
    try {
      const result = await marketplace_backend.buyAsset(listingId);
      if ('ok' in result) {
        const trade = result.ok;
        alert(`Purchase successful! You bought a ${trade.asset.Pet ? trade.asset.Pet.name : 'item'} for ${trade.price} coins.`);
        await this.loadMarketplaceData();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  async handleCancelListing(listingId) {
    this.setLoading(true);
    try {
      const result = await marketplace_backend.cancelListing(listingId);
      if ('ok' in result) {
        await this.loadMarketplaceData();
      } else {
        this.showError(result.err);
      }
    } catch (error) {
      this.showError(error.message);
    }
    this.setLoading(false);
  }

  getPetTypeEmoji(petType) {
    const typeMap = {
      Fire: '🔥',
      Water: '💧',
      Earth: '🌱',
      Air: '💨'
    };
    return typeMap[Object.keys(petType)[0]] || '🐾';
  }

  getHealthBarColor(health, maxHealth) {
    const percentage = (health / maxHealth) * 100;
    if (percentage > 60) return '#4CAF50';
    if (percentage > 30) return '#FF9800';
    return '#F44336';
  }

  renderWelcomeScreen() {
    return html`
      <div class="screen welcome-screen">
        <div class="hero-section">
          <h1 class="game-title">🐾 CryptoPet Adventure</h1>
          <p class="game-subtitle">Adopt, Battle & Trade Crypto Pets on ICP</p>
          
          ${this.gameStats ? html`
            <div class="stats-grid">
              <div class="stat-card">
                <span class="stat-number">${this.gameStats.playersCount}</span>
                <span class="stat-label">Players</span>
              </div>
              <div class="stat-card">
                <span class="stat-number">${this.gameStats.petsCount}</span>
                <span class="stat-label">Pets</span>
              </div>
            </div>
          ` : ''}
        </div>
        
        <form class="register-form" @submit=${this.handleRegisterPlayer.bind(this)}>
          <h2>Join the Adventure</h2>
          <div class="form-group">
            <input 
              id="username" 
              type="text" 
              placeholder="Enter your username" 
              maxlength="20"
              required
            >
          </div>
          <button type="submit" class="btn btn-primary" ?disabled=${this.loading}>
            ${this.loading ? '⏳ Starting...' : '🚀 Start Playing'}
          </button>
        </form>
      </div>
    `;
  }

  renderAdoptScreen() {
    return html`
      <div class="screen adopt-screen">
        <div class="screen-header">
          <button class="btn btn-back" @click=${() => { this.currentScreen = 'dashboard'; this.render(); }}>← Back</button>
          <h2>Adopt a CryptoPet</h2>
        </div>
        
        <form class="adopt-form" @submit=${this.handleAdoptPet.bind(this)}>
          <div class="form-group">
            <label for="petName">Pet Name</label>
            <input 
              id="petName" 
              type="text" 
              placeholder="Enter pet name" 
              maxlength="15"
              required
            >
          </div>
          
          <div class="form-group">
            <label for="petType">Pet Type</label>
            <select id="petType" required>
              <option value="Fire">🔥 Fire</option>
              <option value="Water">💧 Water</option>
              <option value="Earth">🌱 Earth</option>
              <option value="Air">💨 Air</option>
            </select>
          </div>
          
          <div class="adoption-cost">
            <span>Adoption Cost: 💰 100 coins</span>
          </div>
          
          <button type="submit" class="btn btn-primary" ?disabled=${this.loading}>
            ${this.loading ? '⏳ Adopting...' : '❤️ Adopt Pet'}
          </button>
        </form>
      </div>
    `;
  }

  renderDashboard() {
    return html`
      <div class="screen dashboard-screen">
        <div class="dashboard-header">
          <div class="player-info">
            <h2>👋 ${this.player?.username || 'Player'}</h2>
            <div class="player-stats">
              <span class="coins">💰 ${this.player?.coins || 0}</span>
              <span class="level">⭐ Level ${this.player?.level || 1}</span>
            </div>
          </div>
        </div>
        
        <div class="action-buttons">
          <button class="btn btn-secondary" @click=${() => { this.currentScreen = 'adopt'; this.render(); }}>
            ❤️ Adopt Pet
          </button>
          <button class="btn btn-secondary" @click=${() => { this.currentScreen = 'battle'; this.render(); }}>
            ⚔️ Battle
          </button>
          <button class="btn btn-secondary" @click=${async () => { await this.loadMarketplaceData(); this.currentScreen = 'marketplace'; this.render(); }}>
            🏪 Marketplace
          </button>
        </div>
        
        <div class="pets-section">
          <h3>Your Pets (${this.pets.length})</h3>
          ${this.pets.length === 0 ? html`
            <div class="empty-state">
              <p>🐾 No pets yet! Adopt your first CryptoPet to get started.</p>
              <button class="btn btn-primary" @click=${() => { this.currentScreen = 'adopt'; this.render(); }}>
                Adopt First Pet
              </button>
            </div>
          ` : html`
            <div class="pets-grid">
              ${this.pets.map(pet => html`
                <div class="pet-card">
                  <div class="pet-header">
                    <span class="pet-emoji">${this.getPetTypeEmoji(pet.petType)}</span>
                    <span class="pet-name">${pet.name}</span>
                    <span class="pet-level">Lv.${pet.level}</span>
                  </div>
                  
                  <div class="pet-stats">
                    <div class="health-bar">
                      <div class="health-fill" style="width: ${(pet.health / pet.maxHealth) * 100}%; background-color: ${this.getHealthBarColor(pet.health, pet.maxHealth)}"></div>
                      <span class="health-text">${pet.health}/${pet.maxHealth} HP</span>
                    </div>
                    
                    <div class="stat-row">
                      <span>⚔️ ${pet.attack}</span>
                      <span>🛡️ ${pet.defense}</span>
                      <span>✨ ${pet.experience} XP</span>
                    </div>
                  </div>
                  
                  <div class="pet-actions">
                    <button class="btn btn-small" @click=${() => this.handleFeedPet(pet.id)}>
                      🍖 Feed (10💰)
                    </button>
                    <button class="btn btn-small" @click=${() => { this.selectedPet = pet; this.currentScreen = 'battle'; this.render(); }}>
                      ⚔️ Battle
                    </button>
                  </div>
                </div>
              `)}
            </div>
          `}
        </div>
      </div>
    `;
  }

  renderBattleScreen() {
    return html`
      <div class="screen battle-screen">
        <div class="screen-header">
          <button class="btn btn-back" @click=${() => { this.currentScreen = 'dashboard'; this.render(); }}>← Back</button>
          <h2>Battle Arena</h2>
        </div>
        
        <div class="battle-info">
          <p>Select your pet and an opponent to battle!</p>
          <p>Winner gains experience and coins.</p>
        </div>
        
        <div class="coming-soon">
          <h3>🚧 Battle System Coming Soon!</h3>
          <p>We're working on an exciting battle system where you can:</p>
          <ul>
            <li>Challenge other players</li>
            <li>Earn rewards for victories</li>
            <li>Level up your pets</li>
            <li>Climb the leaderboards</li>
          </ul>
        </div>
      </div>
    `;
  }

  renderMarketplaceScreen() {
    return html`
      <div class="screen marketplace-screen">
        <div class="screen-header">
          <button class="btn btn-back" @click=${() => { this.currentScreen = 'dashboard'; this.render(); }}>← Back</button>
          <h2>Marketplace</h2>
        </div>
        
        <div class="marketplace-header">
          <div class="marketplace-balance">
            <span class="balance-label">Marketplace Balance:</span>
            <span class="balance-amount">💰 ${this.marketplaceBalance}</span>
          </div>
          
          <div class="balance-actions">
            <button class="btn btn-small" @click=${() => this.handleDepositCoins(100)}>
              ⬇️ Deposit 100
            </button>
            <button class="btn btn-small" @click=${() => this.handleWithdrawCoins(50)}>
              ⬆️ Withdraw 50
            </button>
          </div>
        </div>
        
        ${this.marketStats ? html`
          <div class="market-stats">
            <div class="stat-item">
              <span class="stat-value">${this.marketStats.activeListings}</span>
              <span class="stat-label">Active Listings</span>
            </div>
            <div class="stat-item">
              <span class="stat-value">${this.marketStats.totalTrades}</span>
              <span class="stat-label">Total Trades</span>
            </div>
            <div class="stat-item">
              <span class="stat-value">${this.marketStats.totalVolume}</span>
              <span class="stat-label">Volume</span>
            </div>
          </div>
        ` : ''}
        
        <div class="marketplace-tabs">
          <button class="tab ${this.selectedTab === 'buy' ? 'active' : ''}" 
                  @click=${() => { this.selectedTab = 'buy'; this.render(); }}>
            🛍️ Buy
          </button>
          <button class="tab ${this.selectedTab === 'sell' ? 'active' : ''}" 
                  @click=${() => { this.selectedTab = 'sell'; this.render(); }}>
            💰 Sell
          </button>
          <button class="tab ${this.selectedTab === 'history' ? 'active' : ''}" 
                  @click=${() => { this.selectedTab = 'history'; this.render(); }}>
            📈 History
          </button>
        </div>
        
        <div class="marketplace-content">
          ${this.selectedTab === 'buy' ? this.renderBuyTab() : ''}
          ${this.selectedTab === 'sell' ? this.renderSellTab() : ''}
          ${this.selectedTab === 'history' ? this.renderHistoryTab() : ''}
        </div>
      </div>
    `;
  }

  renderBuyTab() {
    return html`
      <div class="buy-tab">
        <h3>Available Pets & Items</h3>
        ${this.activeListings.length === 0 ? html`
          <div class="empty-state">
            <p>🛍️ No items for sale right now. Check back later!</p>
          </div>
        ` : html`
          <div class="listings-grid">
            ${this.activeListings.map(listing => html`
              <div class="listing-card">
                <div class="listing-header">
                  ${listing.asset.Pet ? html`
                    <div class="asset-info">
                      <span class="asset-emoji">${this.getPetTypeEmoji(listing.asset.Pet.petType)}</span>
                      <div class="asset-details">
                        <span class="asset-name">${listing.asset.Pet.name}</span>
                        <span class="asset-type">Level ${listing.asset.Pet.level} Pet</span>
                      </div>
                    </div>
                  ` : html`
                    <div class="asset-info">
                      <span class="asset-emoji">🎁</span>
                      <div class="asset-details">
                        <span class="asset-name">${listing.asset.Item?.name || 'Item'}</span>
                        <span class="asset-type">Item</span>
                      </div>
                    </div>
                  `}
                </div>
                
                <div class="listing-price">
                  <span class="price">💰 ${listing.price}</span>
                  <span class="fee">+ ${Math.round(listing.price * 0.025)} fee</span>
                </div>
                
                <div class="listing-actions">
                  <button class="btn btn-primary btn-small" @click=${() => this.handleBuyAsset(listing.id)}>
                    Buy Now
                  </button>
                </div>
              </div>
            `)}
          </div>
        `}
      </div>
    `;
  }

  renderSellTab() {
    return html`
      <div class="sell-tab">
        <h3>Your Assets</h3>
        <p class="sell-info">Select a pet to list on the marketplace:</p>
        
        ${this.pets.length === 0 ? html`
          <div class="empty-state">
            <p>🐾 You need pets to sell. Adopt some pets first!</p>
          </div>
        ` : html`
          <div class="sell-grid">
            ${this.pets.map(pet => html`
              <div class="sell-card">
                <div class="pet-info">
                  <span class="pet-emoji">${this.getPetTypeEmoji(pet.petType)}</span>
                  <div class="pet-details">
                    <span class="pet-name">${pet.name}</span>
                    <span class="pet-stats">Lv.${pet.level} ⚔️${pet.attack} 🛡️${pet.defense}</span>
                  </div>
                </div>
                
                <div class="sell-actions">
                  <button class="btn btn-secondary btn-small" 
                          @click=${() => this.showSellDialog(pet)}>
                    List for Sale
                  </button>
                </div>
              </div>
            `)}
          </div>
        `}
        
        <div class="your-listings">
          <h3>Your Active Listings</h3>
          ${this.userListings.filter(l => l.active).length === 0 ? html`
            <p>No active listings</p>
          ` : html`
            <div class="listings-grid">
              ${this.userListings.filter(l => l.active).map(listing => html`
                <div class="listing-card user-listing">
                  <div class="listing-header">
                    <div class="asset-info">
                      <span class="asset-emoji">${listing.asset.Pet ? this.getPetTypeEmoji(listing.asset.Pet.petType) : '🎁'}</span>
                      <div class="asset-details">
                        <span class="asset-name">${listing.asset.Pet?.name || listing.asset.Item?.name}</span>
                        <span class="asset-type">${listing.asset.Pet ? 'Pet' : 'Item'}</span>
                      </div>
                    </div>
                  </div>
                  
                  <div class="listing-price">
                    <span class="price">💰 ${listing.price}</span>
                  </div>
                  
                  <div class="listing-actions">
                    <button class="btn btn-secondary btn-small" @click=${() => this.handleCancelListing(listing.id)}>
                      Cancel
                    </button>
                  </div>
                </div>
              `)}
            </div>
          `}
        </div>
      </div>
    `;
  }

  renderHistoryTab() {
    return html`
      <div class="history-tab">
        <h3>Recent Trades</h3>
        ${this.recentTrades.length === 0 ? html`
          <div class="empty-state">
            <p>📈 No recent trades to show</p>
          </div>
        ` : html`
          <div class="trades-list">
            ${this.recentTrades.map(trade => html`
              <div class="trade-item">
                <div class="trade-info">
                  <span class="trade-asset">
                    ${trade.asset.Pet ? `🐾 ${trade.asset.Pet.name}` : `🎁 ${trade.asset.Item?.name || 'Item'}`}
                  </span>
                  <span class="trade-price">💰 ${trade.price}</span>
                </div>
                <div class="trade-time">
                  ${new Date(Number(trade.tradedAt / 1000000)).toLocaleDateString()}
                </div>
              </div>
            `)}
          </div>
        `}
      </div>
    `;
  }

  showSellDialog(pet) {
    const price = prompt(`Enter price for ${pet.name} (minimum 10 coins):`);
    if (price && !isNaN(price) && parseInt(price) >= 10) {
      this.handleListPet(pet, parseInt(price));
    } else if (price) {
      this.showError('Invalid price. Minimum is 10 coins.');
    }
  }

  render() {
    let content;
    
    switch (this.currentScreen) {
      case 'welcome':
        content = this.renderWelcomeScreen();
        break;
      case 'adopt':
        content = this.renderAdoptScreen();
        break;
      case 'dashboard':
        content = this.renderDashboard();
        break;
      case 'battle':
        content = this.renderBattleScreen();
        break;
      case 'marketplace':
        content = this.renderMarketplaceScreen();
        break;
      default:
        content = this.renderWelcomeScreen();
    }
    
    const app = html`
      <div class="app">
        ${content}
        
        ${this.error ? html`
          <div class="error-toast">
            ❌ ${this.error}
          </div>
        ` : ''}
        
        ${this.loading ? html`
          <div class="loading-overlay">
            <div class="loading-spinner">⏳</div>
          </div>
        ` : ''}
      </div>
    `;
    
    render(app, document.getElementById('root'));
  }
}

export default CryptoPetApp;
