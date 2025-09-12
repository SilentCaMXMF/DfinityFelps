/**
 * Enhanced Game Map with Classic Mini-Games
 * Interactive buildings containing classic arcade games
 * Each building offers different gameplay experiences and rewards
 */

class EnhancedGameMap {
    constructor() {
        this.mapWidth = 12;
        this.mapHeight = 8;
        this.buildings = new Map();
        this.currentMiniGame = null;
        
        this.initializeBuildings();
    }
    
    initializeBuildings() {
        // Define interactive buildings with classic games
        const buildingData = [
            {
                x: 2, y: 1, type: 'arcade', name: 'Retro Arcade',
                emoji: '🕹️', color: '#ff6b35',
                games: ['pacman', 'space_invaders', 'tetris'],
                description: 'Classic arcade games hall'
            },
            {
                x: 9, y: 1, type: 'sports_center', name: 'Sports Center',
                emoji: '🏟️', color: '#4ecdc4',
                games: ['air_tennis', 'breakout'],
                description: 'Sports and ball games'
            },
            {
                x: 1, y: 4, type: 'casino', name: 'Lucky Casino',
                emoji: '🎰', color: '#ffe66d',
                games: ['slot_machine', 'blackjack'],
                description: 'Try your luck, win ICP!'
            },
            {
                x: 10, y: 4, type: 'puzzle_house', name: 'Puzzle Manor',
                emoji: '🧩', color: '#a8e6cf',
                games: ['snake', 'match3'],
                description: 'Brain teasers and puzzles'
            },
            {
                x: 5, y: 2, type: 'battle_arena', name: 'Battle Arena',
                emoji: '⚔️', color: '#ff8b94',
                games: ['pet_battle', 'pvp_arena'],
                description: 'Pet battles and PvP combat'
            },
            {
                x: 3, y: 6, type: 'workshop', name: 'Pet Workshop',
                emoji: '🔧', color: '#b4a7d6',
                games: ['pet_trainer', 'breeding'],
                description: 'Train and breed your pets'
            },
            {
                x: 8, y: 6, type: 'market', name: 'Trading Post',
                emoji: '🏪', color: '#d4a574',
                games: ['trading', 'auction'],
                description: 'Buy, sell, and trade items'
            },
            {
                x: 6, y: 5, type: 'bank', name: 'ICP Bank',
                emoji: '🏦', color: '#95e1d3',
                games: ['wallet_manager', 'staking'],
                description: 'Manage your ICP and earnings'
            }
        ];
        
        buildingData.forEach(building => {
            this.buildings.set(`${building.x},${building.y}`, building);
        });
    }
    
    getBuildingAt(x, y) {
        return this.buildings.get(`${x},${y}`);
    }
    
    generateEnhancedMap() {
        const biomes = ['forest', 'desert', 'water', 'mountain'];
        const biomeEmojis = {
            forest: '🌲', desert: '🏜️', water: '💧', mountain: '⛰️'
        };
        const biomeColors = {
            forest: 'linear-gradient(45deg, #228B22, #32CD32)',
            desert: 'linear-gradient(45deg, #DAA520, #FFD700)', 
            water: 'linear-gradient(45deg, #4682B4, #87CEEB)',
            mountain: 'linear-gradient(45deg, #696969, #A9A9A9)'
        };
        
        const mapData = [];
        
        for (let y = 0; y < this.mapHeight; y++) {
            for (let x = 0; x < this.mapWidth; x++) {
                const building = this.getBuildingAt(x, y);
                
                if (building) {
                    // Interactive building
                    mapData.push({
                        x, y,
                        type: 'building',
                        subtype: building.type,
                        emoji: building.emoji,
                        name: building.name,
                        description: building.description,
                        games: building.games,
                        color: building.color,
                        interactive: true,
                        onClick: () => this.enterBuilding(building)
                    });
                } else {
                    // Natural terrain
                    const biome = biomes[Math.floor(Math.random() * biomes.length)];
                    mapData.push({
                        x, y,
                        type: 'terrain',
                        subtype: biome,
                        emoji: biomeEmojis[biome],
                        name: biome.charAt(0).toUpperCase() + biome.slice(1),
                        color: biomeColors[biome],
                        interactive: false,
                        encounters: this.getTerrainEncounters(biome)
                    });
                }
            }
        }
        
        return mapData;
    }
    
    getTerrainEncounters(biome) {
        const encounters = {
            forest: [
                { type: 'herb', message: 'Found a rare healing herb!', reward: { icp: 0.01 } },
                { type: 'pet', message: 'A wild pet wants to join you!', reward: { pet: 'random' } }
            ],
            desert: [
                { type: 'treasure', message: 'Ancient coins buried in sand!', reward: { icp: 0.05 } },
                { type: 'oasis', message: 'Refreshing oasis restores energy!', reward: { energy: 20 } }
            ],
            water: [
                { type: 'fish', message: 'Caught a magical fish!', reward: { icp: 0.02 } },
                { type: 'pearl', message: 'Found a shimmering pearl!', reward: { icp: 0.1 } }
            ],
            mountain: [
                { type: 'crystal', message: 'Discovered glowing crystals!', reward: { icp: 0.03 } },
                { type: 'cave', message: 'Hidden cave with treasures!', reward: { icp: 0.15 } }
            ]
        };
        
        return encounters[biome] || [];
    }
    
    enterBuilding(building) {
        console.log(`Entering ${building.name}...`);
        
        // Show building interface
        this.showBuildingInterface(building);
    }
    
    showBuildingInterface(building) {
        const modal = this.createBuildingModal(building);
        document.body.appendChild(modal);
    }
    
    createBuildingModal(building) {
        const modal = document.createElement('div');
        modal.className = 'building-modal';
        modal.style.cssText = `
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: rgba(0,0,0,0.9);
            z-index: 2000;
            display: flex;
            align-items: center;
            justify-content: center;
        `;
        
        const content = document.createElement('div');
        content.style.cssText = `
            background: linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%);
            border-radius: 15px;
            padding: 30px;
            max-width: 600px;
            width: 90%;
            max-height: 80vh;
            overflow-y: auto;
            border: 2px solid ${building.color};
            box-shadow: 0 10px 30px rgba(0,0,0,0.5);
        `;
        
        content.innerHTML = `
            <div style="text-align: center; margin-bottom: 20px;">
                <div style="font-size: 48px; margin-bottom: 10px;">${building.emoji}</div>
                <h2 style="color: ${building.color}; margin-bottom: 10px;">${building.name}</h2>
                <p style="color: #ccc; margin-bottom: 20px;">${building.description}</p>
            </div>
            
            <div class="games-grid" style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 15px; margin-bottom: 20px;">
                ${building.games.map(game => this.createGameButton(game, building)).join('')}
            </div>
            
            <div style="text-align: center;">
                <button onclick="this.parentElement.parentElement.parentElement.remove()" 
                        style="background: #e94560; border: none; border-radius: 20px; padding: 10px 20px; color: white; font-size: 16px; cursor: pointer;">
                    🚪 Exit Building
                </button>
            </div>
        `;
        
        modal.appendChild(content);
        return modal;
    }
    
    createGameButton(gameId, building) {
        const gameInfo = this.getGameInfo(gameId);
        
        return `
            <div class="game-button" onclick="window.enhancedGameMap.startMiniGame('${gameId}', '${building.type}')" 
                 style="background: rgba(${building.color}33); border: 2px solid ${building.color}; border-radius: 10px; 
                        padding: 15px; cursor: pointer; transition: all 0.3s; text-align: center;">
                <div style="font-size: 32px; margin-bottom: 8px;">${gameInfo.emoji}</div>
                <div style="font-weight: bold; color: white; margin-bottom: 5px;">${gameInfo.name}</div>
                <div style="font-size: 12px; color: #ccc; margin-bottom: 10px;">${gameInfo.description}</div>
                <div style="font-size: 14px; color: #00ff88;">
                    🎯 Rewards: ${gameInfo.rewards}
                </div>
            </div>
        `;
    }
    
    getGameInfo(gameId) {
        const games = {
            pacman: {
                name: 'Pac-Man Adventure',
                emoji: '👻',
                description: 'Collect dots, avoid ghosts!',
                rewards: 'Up to 0.1 ICP'
            },
            space_invaders: {
                name: 'Space Invaders',
                emoji: '👾',
                description: 'Defend Earth from aliens!',
                rewards: 'Up to 0.15 ICP'
            },
            tetris: {
                name: 'Block Stacker',
                emoji: '🧱',
                description: 'Stack blocks, clear lines!',
                rewards: 'Up to 0.08 ICP'
            },
            air_tennis: {
                name: 'Air Tennis',
                emoji: '🎾',
                description: 'Classic paddle ball game!',
                rewards: 'Up to 0.05 ICP'
            },
            breakout: {
                name: 'Breakout',
                emoji: '🧱',
                description: 'Break all the bricks!',
                rewards: 'Up to 0.12 ICP'
            },
            snake: {
                name: 'Snake Classic',
                emoji: '🐍',
                description: 'Grow your snake, avoid walls!',
                rewards: 'Up to 0.06 ICP'
            },
            slot_machine: {
                name: 'Lucky Slots',
                emoji: '🎰',
                description: 'Spin to win big!',
                rewards: 'Up to 1.0 ICP'
            },
            blackjack: {
                name: 'Blackjack 21',
                emoji: '🃏',
                description: 'Beat the dealer!',
                rewards: 'Up to 0.5 ICP'
            },
            match3: {
                name: 'Gem Matcher',
                emoji: '💎',
                description: 'Match 3 or more gems!',
                rewards: 'Up to 0.07 ICP'
            },
            pet_battle: {
                name: 'Pet Battles',
                emoji: '⚔️',
                description: 'Battle with your pets!',
                rewards: 'Up to 0.25 ICP'
            },
            pvp_arena: {
                name: 'PvP Arena',
                emoji: '🏟️',
                description: 'Fight other players!',
                rewards: 'Up to 0.3 ICP'
            },
            pet_trainer: {
                name: 'Pet Training',
                emoji: '🎯',
                description: 'Train your pets!',
                rewards: 'Pet XP + Items'
            },
            breeding: {
                name: 'Pet Breeding',
                emoji: '🥚',
                description: 'Breed new pet variants!',
                rewards: 'New Pets'
            },
            trading: {
                name: 'Trading Hub',
                emoji: '💱',
                description: 'Trade with other players!',
                rewards: 'Player Items'
            },
            auction: {
                name: 'Auction House',
                emoji: '🔨',
                description: 'Bid on rare items!',
                rewards: 'Rare NFTs'
            },
            wallet_manager: {
                name: 'Wallet Services',
                emoji: '💰',
                description: 'Manage your ICP!',
                rewards: 'Account Management'
            },
            staking: {
                name: 'ICP Staking',
                emoji: '📈',
                description: 'Stake ICP for rewards!',
                rewards: 'Staking Rewards'
            }
        };
        
        return games[gameId] || { name: 'Unknown Game', emoji: '❓', description: 'Coming soon!', rewards: 'TBD' };
    }
    
    startMiniGame(gameId, buildingType) {
        console.log(`Starting mini-game: ${gameId} in ${buildingType}`);
        
        // Close building modal
        const modal = document.querySelector('.building-modal');
        if (modal) modal.remove();
        
        // Launch specific mini-game
        switch (gameId) {
            case 'pacman':
                this.startPacMan();
                break;
            case 'space_invaders':
                this.startSpaceInvaders();
                break;
            case 'tetris':
                this.startTetris();
                break;
            case 'air_tennis':
                this.startAirTennis();
                break;
            case 'breakout':
                this.startBreakout();
                break;
            case 'snake':
                this.startSnake();
                break;
            case 'slot_machine':
                this.startSlotMachine();
                break;
            case 'blackjack':
                this.startBlackjack();
                break;
            case 'match3':
                this.startMatch3();
                break;
            default:
                alert(`${this.getGameInfo(gameId).name} coming soon! 🎮`);
        }
    }
    
    createMiniGameContainer(gameTitle, gameId) {
        const container = document.createElement('div');
        container.id = `minigame-${gameId}`;
        container.className = 'minigame-container';
        container.style.cssText = `
            position: fixed;
            top: 0; left: 0; right: 0; bottom: 0;
            background: #000;
            z-index: 3000;
            display: flex;
            flex-direction: column;
            color: white;
            font-family: 'Courier New', monospace;
        `;
        
        const header = document.createElement('div');
        header.style.cssText = `
            background: #1a1a2e;
            padding: 10px 20px;
            display: flex;
            justify-content: space-between;
            align-items: center;
            border-bottom: 2px solid #e94560;
        `;
        
        header.innerHTML = `
            <div style="color: #e94560; font-size: 18px; font-weight: bold;">🎮 ${gameTitle}</div>
            <div>
                <span id="game-score-${gameId}" style="margin-right: 20px;">Score: 0</span>
                <button onclick="this.closest('.minigame-container').remove()" 
                        style="background: #e94560; border: none; border-radius: 5px; padding: 5px 10px; color: white; cursor: pointer;">
                    ❌ Exit
                </button>
            </div>
        `;
        
        const gameArea = document.createElement('div');
        gameArea.id = `game-area-${gameId}`;
        gameArea.style.cssText = `
            flex: 1;
            position: relative;
            background: #111;
            overflow: hidden;
        `;
        
        container.appendChild(header);
        container.appendChild(gameArea);
        document.body.appendChild(container);
        
        return { container, gameArea };
    }
    
    startPacMan() {
        const { container, gameArea } = this.createMiniGameContainer('Pac-Man Adventure', 'pacman');
        
        // Simple Pac-Man implementation
        gameArea.innerHTML = `
            <canvas id="pacman-canvas" width="600" height="400" style="border: 2px solid #e94560; margin: 20px auto; display: block;"></canvas>
            <div style="text-align: center; padding: 20px; color: #ccc;">
                <div style="margin-bottom: 10px;">🕹️ Use WASD or Arrow Keys to move</div>
                <div>Collect all dots to win ICP rewards! 💰</div>
            </div>
        `;
        
        const canvas = document.getElementById('pacman-canvas');
        const ctx = canvas.getContext('2d');
        
        // Simple Pac-Man game logic
        const game = {
            player: { x: 50, y: 50, size: 20, direction: 'right' },
            dots: [],
            ghosts: [],
            score: 0,
            running: true
        };
        
        // Generate dots
        for (let x = 50; x < 550; x += 30) {
            for (let y = 50; y < 350; y += 30) {
                if (Math.random() > 0.3) {
                    game.dots.push({ x, y, size: 5 });
                }
            }
        }
        
        // Generate ghosts
        for (let i = 0; i < 3; i++) {
            game.ghosts.push({
                x: 100 + i * 150,
                y: 100 + i * 50,
                size: 18,
                direction: ['up', 'down', 'left', 'right'][i % 4]
            });
        }
        
        const gameLoop = () => {
            if (!game.running) return;
            
            // Clear canvas
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            
            // Draw dots
            ctx.fillStyle = '#ffff00';
            game.dots.forEach((dot, index) => {
                ctx.beginPath();
                ctx.arc(dot.x, dot.y, dot.size, 0, 2 * Math.PI);
                ctx.fill();
                
                // Check collision with player
                const dx = game.player.x - dot.x;
                const dy = game.player.y - dot.y;
                if (Math.sqrt(dx * dx + dy * dy) < game.player.size) {
                    game.dots.splice(index, 1);
                    game.score += 10;
                    document.getElementById('game-score-pacman').textContent = `Score: ${game.score}`;
                }
            });
            
            // Draw player (Pac-Man)
            ctx.fillStyle = '#ffff00';
            ctx.beginPath();
            ctx.arc(game.player.x, game.player.y, game.player.size, 0, 2 * Math.PI);
            ctx.fill();
            
            // Draw ghosts
            ctx.fillStyle = '#ff0080';
            game.ghosts.forEach(ghost => {
                ctx.beginPath();
                ctx.arc(ghost.x, ghost.y, ghost.size, 0, 2 * Math.PI);
                ctx.fill();
                
                // Move ghost
                switch (ghost.direction) {
                    case 'up': ghost.y -= 1; break;
                    case 'down': ghost.y += 1; break;
                    case 'left': ghost.x -= 1; break;
                    case 'right': ghost.x += 1; break;
                }
                
                // Bounce off walls
                if (ghost.x <= 0 || ghost.x >= canvas.width) ghost.direction = ghost.direction === 'left' ? 'right' : 'left';
                if (ghost.y <= 0 || ghost.y >= canvas.height) ghost.direction = ghost.direction === 'up' ? 'down' : 'up';
            });
            
            // Check win condition
            if (game.dots.length === 0) {
                this.endMiniGame('pacman', game.score, true);
                return;
            }
            
            requestAnimationFrame(gameLoop);
        };
        
        // Controls
        document.addEventListener('keydown', (e) => {
            if (!game.running) return;
            
            const speed = 3;
            switch (e.key.toLowerCase()) {
                case 'w':
                case 'arrowup':
                    if (game.player.y > game.player.size) {
                        game.player.y -= speed;
                        game.player.direction = 'up';
                    }
                    break;
                case 's':
                case 'arrowdown':
                    if (game.player.y < canvas.height - game.player.size) {
                        game.player.y += speed;
                        game.player.direction = 'down';
                    }
                    break;
                case 'a':
                case 'arrowleft':
                    if (game.player.x > game.player.size) {
                        game.player.x -= speed;
                        game.player.direction = 'left';
                    }
                    break;
                case 'd':
                case 'arrowright':
                    if (game.player.x < canvas.width - game.player.size) {
                        game.player.x += speed;
                        game.player.direction = 'right';
                    }
                    break;
            }
        });
        
        gameLoop();
    }
    
    startSpaceInvaders() {
        const { container, gameArea } = this.createMiniGameContainer('Space Invaders', 'space_invaders');
        
        gameArea.innerHTML = `
            <canvas id="space-canvas" width="600" height="500" style="border: 2px solid #e94560; margin: 20px auto; display: block;"></canvas>
            <div style="text-align: center; padding: 20px; color: #ccc;">
                <div style="margin-bottom: 10px;">🕹️ Use A/D or Arrow Keys to move, SPACE to shoot</div>
                <div>Destroy all invaders to win! 👾</div>
            </div>
        `;
        
        const canvas = document.getElementById('space-canvas');
        const ctx = canvas.getContext('2d');
        
        // Space Invaders game logic
        const game = {
            player: { x: 275, y: 450, width: 50, height: 30, speed: 5 },
            bullets: [],
            invaders: [],
            score: 0,
            running: true
        };
        
        // Create invaders grid
        for (let row = 0; row < 5; row++) {
            for (let col = 0; col < 10; col++) {
                game.invaders.push({
                    x: 60 + col * 48,
                    y: 50 + row * 40,
                    width: 40,
                    height: 30,
                    alive: true
                });
            }
        }
        
        const gameLoop = () => {
            if (!game.running) return;
            
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            
            // Draw player
            ctx.fillStyle = '#00ff00';
            ctx.fillRect(game.player.x, game.player.y, game.player.width, game.player.height);
            
            // Draw bullets
            ctx.fillStyle = '#ffffff';
            game.bullets.forEach((bullet, index) => {
                bullet.y -= 8;
                ctx.fillRect(bullet.x, bullet.y, 3, 10);
                
                // Remove bullets that go off screen
                if (bullet.y < 0) {
                    game.bullets.splice(index, 1);
                }
            });
            
            // Draw invaders
            ctx.fillStyle = '#ff0080';
            game.invaders.forEach(invader => {
                if (invader.alive) {
                    ctx.fillRect(invader.x, invader.y, invader.width, invader.height);
                    
                    // Check bullet collision
                    game.bullets.forEach((bullet, bulletIndex) => {
                        if (bullet.x > invader.x && bullet.x < invader.x + invader.width &&
                            bullet.y > invader.y && bullet.y < invader.y + invader.height) {
                            invader.alive = false;
                            game.bullets.splice(bulletIndex, 1);
                            game.score += 100;
                            document.getElementById('game-score-space_invaders').textContent = `Score: ${game.score}`;
                        }
                    });
                }
            });
            
            // Check win condition
            if (game.invaders.every(invader => !invader.alive)) {
                this.endMiniGame('space_invaders', game.score, true);
                return;
            }
            
            requestAnimationFrame(gameLoop);
        };
        
        // Controls
        document.addEventListener('keydown', (e) => {
            if (!game.running) return;
            
            switch (e.key.toLowerCase()) {
                case 'a':
                case 'arrowleft':
                    if (game.player.x > 0) game.player.x -= game.player.speed;
                    break;
                case 'd':
                case 'arrowright':
                    if (game.player.x < canvas.width - game.player.width) game.player.x += game.player.speed;
                    break;
                case ' ':
                    game.bullets.push({
                        x: game.player.x + game.player.width / 2,
                        y: game.player.y
                    });
                    e.preventDefault();
                    break;
            }
        });
        
        gameLoop();
    }
    
    startAirTennis() {
        const { container, gameArea } = this.createMiniGameContainer('Air Tennis', 'air_tennis');
        
        gameArea.innerHTML = `
            <canvas id="tennis-canvas" width="600" height="400" style="border: 2px solid #e94560; margin: 20px auto; display: block;"></canvas>
            <div style="text-align: center; padding: 20px; color: #ccc;">
                <div style="margin-bottom: 10px;">🕹️ Use W/S or Arrow Keys to move paddle</div>
                <div>Don't let the ball pass you! 🎾</div>
            </div>
        `;
        
        const canvas = document.getElementById('tennis-canvas');
        const ctx = canvas.getContext('2d');
        
        // Air Tennis game logic
        const game = {
            player: { x: 20, y: 150, width: 10, height: 80, speed: 6 },
            ai: { x: 570, y: 150, width: 10, height: 80, speed: 3 },
            ball: { x: 300, y: 200, radius: 8, speedX: 4, speedY: 2 },
            score: { player: 0, ai: 0 },
            running: true
        };
        
        const gameLoop = () => {
            if (!game.running) return;
            
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            
            // Draw center line
            ctx.strokeStyle = '#ffffff';
            ctx.setLineDash([5, 5]);
            ctx.beginPath();
            ctx.moveTo(canvas.width / 2, 0);
            ctx.lineTo(canvas.width / 2, canvas.height);
            ctx.stroke();
            ctx.setLineDash([]);
            
            // Draw paddles
            ctx.fillStyle = '#00ff00';
            ctx.fillRect(game.player.x, game.player.y, game.player.width, game.player.height);
            
            ctx.fillStyle = '#ff0080';
            ctx.fillRect(game.ai.x, game.ai.y, game.ai.width, game.ai.height);
            
            // Draw ball
            ctx.fillStyle = '#ffff00';
            ctx.beginPath();
            ctx.arc(game.ball.x, game.ball.y, game.ball.radius, 0, 2 * Math.PI);
            ctx.fill();
            
            // Move ball
            game.ball.x += game.ball.speedX;
            game.ball.y += game.ball.speedY;
            
            // Ball collision with top/bottom walls
            if (game.ball.y <= game.ball.radius || game.ball.y >= canvas.height - game.ball.radius) {
                game.ball.speedY = -game.ball.speedY;
            }
            
            // Ball collision with player paddle
            if (game.ball.x - game.ball.radius <= game.player.x + game.player.width &&
                game.ball.y >= game.player.y && game.ball.y <= game.player.y + game.player.height) {
                game.ball.speedX = Math.abs(game.ball.speedX);
            }
            
            // Ball collision with AI paddle
            if (game.ball.x + game.ball.radius >= game.ai.x &&
                game.ball.y >= game.ai.y && game.ball.y <= game.ai.y + game.ai.height) {
                game.ball.speedX = -Math.abs(game.ball.speedX);
            }
            
            // AI movement
            if (game.ai.y + game.ai.height / 2 < game.ball.y - 35) {
                game.ai.y += game.ai.speed;
            } else if (game.ai.y + game.ai.height / 2 > game.ball.y + 35) {
                game.ai.y -= game.ai.speed;
            }
            
            // Keep AI paddle in bounds
            game.ai.y = Math.max(0, Math.min(canvas.height - game.ai.height, game.ai.y));
            
            // Score points
            if (game.ball.x < 0) {
                game.score.ai++;
                this.resetBall(game);
            } else if (game.ball.x > canvas.width) {
                game.score.player++;
                this.resetBall(game);
            }
            
            // Draw score
            ctx.fillStyle = '#ffffff';
            ctx.font = '24px monospace';
            ctx.fillText(`${game.score.player}`, canvas.width / 2 - 50, 30);
            ctx.fillText(`${game.score.ai}`, canvas.width / 2 + 30, 30);
            
            // Update game score display
            document.getElementById('game-score-air_tennis').textContent = `Score: ${game.score.player}`;
            
            // Check win condition
            if (game.score.player >= 5) {
                this.endMiniGame('air_tennis', game.score.player * 100, true);
                return;
            } else if (game.score.ai >= 5) {
                this.endMiniGame('air_tennis', game.score.player * 50, false);
                return;
            }
            
            requestAnimationFrame(gameLoop);
        };
        
        // Controls
        document.addEventListener('keydown', (e) => {
            if (!game.running) return;
            
            switch (e.key.toLowerCase()) {
                case 'w':
                case 'arrowup':
                    if (game.player.y > 0) game.player.y -= game.player.speed;
                    break;
                case 's':
                case 'arrowdown':
                    if (game.player.y < canvas.height - game.player.height) game.player.y += game.player.speed;
                    break;
            }
        });
        
        gameLoop();
    }
    
    resetBall(game) {
        game.ball.x = 300;
        game.ball.y = 200;
        game.ball.speedX = -game.ball.speedX;
        game.ball.speedY = Math.random() * 4 - 2;
    }
    
    startSnake() {
        const { container, gameArea } = this.createMiniGameContainer('Snake Classic', 'snake');
        
        gameArea.innerHTML = `
            <canvas id="snake-canvas" width="500" height="500" style="border: 2px solid #e94560; margin: 20px auto; display: block;"></canvas>
            <div style="text-align: center; padding: 20px; color: #ccc;">
                <div style="margin-bottom: 10px;">🕹️ Use WASD or Arrow Keys to control the snake</div>
                <div>Eat food to grow, avoid walls and yourself! 🐍</div>
            </div>
        `;
        
        const canvas = document.getElementById('snake-canvas');
        const ctx = canvas.getContext('2d');
        
        const gridSize = 20;
        const game = {
            snake: [{ x: 200, y: 200 }],
            direction: { x: gridSize, y: 0 },
            food: { x: 300, y: 300 },
            score: 0,
            running: true
        };
        
        const gameLoop = () => {
            if (!game.running) return;
            
            // Move snake
            const head = { x: game.snake[0].x + game.direction.x, y: game.snake[0].y + game.direction.y };
            
            // Check wall collision
            if (head.x < 0 || head.x >= canvas.width || head.y < 0 || head.y >= canvas.height) {
                this.endMiniGame('snake', game.score, false);
                return;
            }
            
            // Check self collision
            if (game.snake.some(segment => segment.x === head.x && segment.y === head.y)) {
                this.endMiniGame('snake', game.score, false);
                return;
            }
            
            game.snake.unshift(head);
            
            // Check food collision
            if (head.x === game.food.x && head.y === game.food.y) {
                game.score += 10;
                document.getElementById('game-score-snake').textContent = `Score: ${game.score}`;
                
                // Generate new food
                game.food = {
                    x: Math.floor(Math.random() * canvas.width / gridSize) * gridSize,
                    y: Math.floor(Math.random() * canvas.height / gridSize) * gridSize
                };
            } else {
                game.snake.pop();
            }
            
            // Clear and draw
            ctx.clearRect(0, 0, canvas.width, canvas.height);
            
            // Draw snake
            ctx.fillStyle = '#00ff00';
            game.snake.forEach(segment => {
                ctx.fillRect(segment.x, segment.y, gridSize, gridSize);
            });
            
            // Draw food
            ctx.fillStyle = '#ff0000';
            ctx.fillRect(game.food.x, game.food.y, gridSize, gridSize);
            
            setTimeout(gameLoop, 150);
        };
        
        // Controls
        document.addEventListener('keydown', (e) => {
            if (!game.running) return;
            
            switch (e.key.toLowerCase()) {
                case 'w':
                case 'arrowup':
                    if (game.direction.y === 0) game.direction = { x: 0, y: -gridSize };
                    break;
                case 's':
                case 'arrowdown':
                    if (game.direction.y === 0) game.direction = { x: 0, y: gridSize };
                    break;
                case 'a':
                case 'arrowleft':
                    if (game.direction.x === 0) game.direction = { x: -gridSize, y: 0 };
                    break;
                case 'd':
                case 'arrowright':
                    if (game.direction.x === 0) game.direction = { x: gridSize, y: 0 };
                    break;
            }
        });
        
        gameLoop();
    }
    
    startSlotMachine() {
        const { container, gameArea } = this.createMiniGameContainer('Lucky Slots', 'slot_machine');
        
        gameArea.innerHTML = `
            <div style="text-align: center; padding: 40px;">
                <div style="font-size: 48px; margin-bottom: 30px;">🎰</div>
                <div style="display: flex; justify-content: center; gap: 20px; margin-bottom: 30px;">
                    <div id="reel1" style="font-size: 48px; border: 3px solid #e94560; padding: 20px; border-radius: 10px;">🍎</div>
                    <div id="reel2" style="font-size: 48px; border: 3px solid #e94560; padding: 20px; border-radius: 10px;">🍌</div>
                    <div id="reel3" style="font-size: 48px; border: 3px solid #e94560; padding: 20px; border-radius: 10px;">🍒</div>
                </div>
                <div style="margin-bottom: 20px; color: #ccc;">
                    <div>Bet: 0.01 ICP per spin</div>
                    <div style="margin-top: 10px;">Match 3 symbols to win!</div>
                </div>
                <button id="spin-button" onclick="window.enhancedGameMap.spinSlots()" 
                        style="background: #e94560; border: none; border-radius: 20px; padding: 15px 30px; color: white; font-size: 18px; cursor: pointer;">
                    🎰 SPIN (0.01 ICP)
                </button>
                <div id="slot-result" style="margin-top: 20px; font-size: 18px; min-height: 30px;"></div>
            </div>
        `;
    }
    
    spinSlots() {
        const symbols = ['🍎', '🍌', '🍒', '🍇', '🍊', '⭐', '💎', '🔔'];
        const reels = ['reel1', 'reel2', 'reel3'];
        const spinButton = document.getElementById('spin-button');
        const resultDiv = document.getElementById('slot-result');
        
        spinButton.disabled = true;
        spinButton.textContent = '🎰 SPINNING...';
        resultDiv.textContent = '';
        
        // Animate spinning
        let spinCount = 0;
        const spinInterval = setInterval(() => {
            reels.forEach(reel => {
                document.getElementById(reel).textContent = symbols[Math.floor(Math.random() * symbols.length)];
            });
            
            spinCount++;
            if (spinCount >= 20) {
                clearInterval(spinInterval);
                
                // Final result
                const finalSymbols = reels.map(reel => {
                    const symbol = symbols[Math.floor(Math.random() * symbols.length)];
                    document.getElementById(reel).textContent = symbol;
                    return symbol;
                });
                
                // Check for wins
                const allMatch = finalSymbols[0] === finalSymbols[1] && finalSymbols[1] === finalSymbols[2];
                const twoMatch = finalSymbols[0] === finalSymbols[1] || finalSymbols[1] === finalSymbols[2] || finalSymbols[0] === finalSymbols[2];
                
                let winAmount = 0;
                if (allMatch) {
                    if (finalSymbols[0] === '💎') winAmount = 1.0;
                    else if (finalSymbols[0] === '⭐') winAmount = 0.5;
                    else winAmount = 0.2;
                    resultDiv.innerHTML = `<div style="color: #00ff88;">🎉 JACKPOT! Won ${winAmount} ICP! 🎉</div>`;
                } else if (twoMatch) {
                    winAmount = 0.05;
                    resultDiv.innerHTML = `<div style="color: #ffff00;">✨ Two match! Won ${winAmount} ICP! ✨</div>`;
                } else {
                    resultDiv.innerHTML = `<div style="color: #ff6b7a;">💸 No match. Try again!</div>`;
                }
                
                const currentScore = parseInt(document.getElementById('game-score-slot_machine').textContent.split(' ')[1]);
                document.getElementById('game-score-slot_machine').textContent = `Score: ${currentScore + Math.floor(winAmount * 1000)}`;
                
                spinButton.disabled = false;
                spinButton.textContent = '🎰 SPIN (0.01 ICP)';
            }
        }, 100);
    }
    
    // Simplified versions of other games...
    startTetris() { alert('Tetris coming soon! 🧱'); }
    startBreakout() { alert('Breakout coming soon! 🧱'); }
    startBlackjack() { alert('Blackjack coming soon! 🃏'); }
    startMatch3() { alert('Match 3 coming soon! 💎'); }
    
    endMiniGame(gameId, score, won) {
        const container = document.getElementById(`minigame-${gameId}`);
        if (container) {
            // Calculate ICP reward based on performance
            const baseReward = won ? 0.05 : 0.01;
            const scoreMultiplier = Math.min(score / 1000, 2);
            const icpReward = (baseReward * (1 + scoreMultiplier)).toFixed(4);
            
            const overlay = document.createElement('div');
            overlay.style.cssText = `
                position: absolute; top: 0; left: 0; right: 0; bottom: 0;
                background: rgba(0,0,0,0.8); display: flex; align-items: center; justify-content: center;
                flex-direction: column; color: white; font-size: 24px; text-align: center;
            `;
            
            overlay.innerHTML = `
                <div style="font-size: 48px; margin-bottom: 20px;">${won ? '🎉' : '💔'}</div>
                <div style="margin-bottom: 10px;">${won ? 'Congratulations!' : 'Game Over!'}</div>
                <div style="margin-bottom: 10px;">Final Score: ${score}</div>
                <div style="margin-bottom: 20px; color: #00ff88;">Earned: ${icpReward} ICP</div>
                <button onclick="this.closest('.minigame-container').remove()" 
                        style="background: #e94560; border: none; border-radius: 20px; padding: 10px 20px; color: white; font-size: 16px; cursor: pointer;">
                    🏠 Return to Game
                </button>
            `;
            
            container.appendChild(overlay);
            
            // Here you would actually award the ICP to the player's wallet
            console.log(`Player earned ${icpReward} ICP from ${gameId}!`);
        }
    }
}

// Initialize enhanced map
if (typeof window !== 'undefined') {
    window.EnhancedGameMap = EnhancedGameMap;
    window.enhancedGameMap = new EnhancedGameMap();
}

// Export for Node.js
if (typeof module !== 'undefined' && module.exports) {
    module.exports = EnhancedGameMap;
}