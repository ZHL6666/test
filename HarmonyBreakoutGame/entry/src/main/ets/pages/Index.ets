@Entry
@Component
struct Index {
  @State canvasWidth: number = 400;
  @State canvasHeight: number = 600;
  
  // 游戏状态
  @State score: number = 0;
  @State lives: number = 3;
  @State gameOver: boolean = false;
  @State gameStarted: boolean = false;
  
  // 挡板位置
  @State paddleX: number = 175;
  @State paddleWidth: number = 80;
  @State paddleHeight: number = 15;
  
  // 球的位置和速度
  @State ballX: number = 200;
  @State ballY: number = 300;
  @State ballRadius: number = 8;
  @State ballSpeedX: number = 3;
  @State ballSpeedY: number = -3;
  
  // 砖块
  @State brickRowCount: number = 5;
  @State brickColumnCount: number = 8;
  @State brickWidth: number = 45;
  @State brickHeight: number = 20;
  @State brickPadding: number = 5;
  @State brickOffsetTop: number = 50;
  @State brickOffsetLeft: number = 5;
  @State bricks: Array<Array<{x: number, y: number, status: number}>> = [];
  
  aboutToAppear() {
    this.initBricks();
  }
  
  initBricks() {
    let newBricks: Array<Array<{x: number, y: number, status: number}>> = [];
    for (let c = 0; c < this.brickColumnCount; c++) {
      newBricks[c] = [];
      for (let r = 0; r < this.brickRowCount; r++) {
        newBricks[c][r] = { 
          x: 0, 
          y: 0, 
          status: 1 
        };
      }
    }
    this.bricks = newBricks;
  }
  
  resetBall() {
    this.ballX = this.canvasWidth / 2;
    this.ballY = this.canvasHeight - 50;
    this.ballSpeedX = 3 * (Math.random() > 0.5 ? 1 : -1);
    this.ballSpeedY = -3;
    this.paddleX = (this.canvasWidth - this.paddleWidth) / 2;
  }
  
  updateGame() {
    if (this.gameOver || !this.gameStarted) {
      return;
    }
    
    // 更新球的位置
    this.ballX += this.ballSpeedX;
    this.ballY += this.ballSpeedY;
    
    // 检测左右墙壁碰撞
    if (this.ballX + this.ballRadius > this.canvasWidth || this.ballX - this.ballRadius < 0) {
      this.ballSpeedX = -this.ballSpeedX;
    }
    
    // 检测顶部碰撞
    if (this.ballY - this.ballRadius < 0) {
      this.ballSpeedY = -this.ballSpeedY;
    }
    
    // 检测底部碰撞（球掉落）
    if (this.ballY + this.ballRadius > this.canvasHeight) {
      this.lives--;
      if (this.lives <= 0) {
        this.gameOver = true;
      } else {
        this.resetBall();
      }
    }
    
    // 检测挡板碰撞
    if (this.ballY + this.ballRadius >= this.canvasHeight - 30 &&
        this.ballY - this.ballRadius <= this.canvasHeight - 30 + this.paddleHeight &&
        this.ballX >= this.paddleX &&
        this.ballX <= this.paddleX + this.paddleWidth) {
      this.ballSpeedY = -Math.abs(this.ballSpeedY);
    }
    
    // 检测砖块碰撞
    for (let c = 0; c < this.brickColumnCount; c++) {
      for (let r = 0; r < this.brickRowCount; r++) {
        let b = this.bricks[c][r];
        if (b.status === 1) {
          let brickX = c * (this.brickWidth + this.brickPadding) + this.brickOffsetLeft;
          let brickY = r * (this.brickHeight + this.brickPadding) + this.brickOffsetTop;
          
          if (this.ballX > brickX && 
              this.ballX < brickX + this.brickWidth && 
              this.ballY > brickY && 
              this.ballY < brickY + this.brickHeight) {
            this.ballSpeedY = -this.ballSpeedY;
            b.status = 0;
            this.score += 10;
            
            // 检查是否获胜
            if (this.score === this.brickRowCount * this.brickColumnCount * 10) {
              this.gameOver = true;
            }
          }
        }
      }
    }
  }
  
  build() {
    Column() {
      // 游戏标题和分数
      Row() {
        Text('Breakout Game')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Blank()
        
        Text(`Score: ${this.score}`)
          .fontSize(18)
          .fontColor('#666666')
        
        Text(`Lives: ${this.lives}`)
          .fontSize(18)
          .fontColor('#666666')
          .margin({ left: 20 })
      }
      .width('100%')
      .padding(20)
      
      // 游戏画布
      Canvas(this.canvasWidth, this.canvasHeight)
        .backgroundColor('#f0f0f0')
        .border({ width: 2, color: '#333333' })
        .onReady((canvas: RenderingContext) => {
          let ctx = canvas as CanvasRenderingContext2D;
          
          // 绘制游戏
          const draw = () => {
            // 清空画布
            ctx.clearRect(0, 0, this.canvasWidth, this.canvasHeight);
            
            // 绘制砖块
            for (let c = 0; c < this.brickColumnCount; c++) {
              for (let r = 0; r < this.brickRowCount; r++) {
                if (this.bricks[c][r].status === 1) {
                  let brickX = c * (this.brickWidth + this.brickPadding) + this.brickOffsetLeft;
                  let brickY = r * (this.brickHeight + this.brickPadding) + this.brickOffsetTop;
                  
                  // 根据行数设置不同颜色
                  let colors = ['#FF6B6B', '#4ECDC4', '#45B7D1', '#96CEB4', '#FFEAA7'];
                  ctx.fillStyle = colors[r % colors.length];
                  ctx.fillRect(brickX, brickY, this.brickWidth, this.brickHeight);
                }
              }
            }
            
            // 绘制挡板
            ctx.fillStyle = '#2C3E50';
            ctx.fillRect(this.paddleX, this.canvasHeight - 30, this.paddleWidth, this.paddleHeight);
            
            // 绘制球
            ctx.beginPath();
            ctx.arc(this.ballX, this.ballY, this.ballRadius, 0, Math.PI * 2);
            ctx.fillStyle = '#E74C3C';
            ctx.fill();
            ctx.closePath();
            
            // 如果游戏结束，显示文字
            if (this.gameOver) {
              ctx.font = '30px Arial';
              ctx.fillStyle = '#333333';
              ctx.textAlign = 'center';
              if (this.lives <= 0) {
                ctx.fillText('Game Over!', this.canvasWidth / 2, this.canvasHeight / 2);
              } else {
                ctx.fillText('You Win!', this.canvasWidth / 2, this.canvasHeight / 2);
              }
              ctx.font = '20px Arial';
              ctx.fillText('Click to restart', this.canvasWidth / 2, this.canvasHeight / 2 + 40);
            }
            
            // 如果游戏未开始，显示开始提示
            if (!this.gameStarted && !this.gameOver) {
              ctx.font = '24px Arial';
              ctx.fillStyle = '#333333';
              ctx.textAlign = 'center';
              ctx.fillText('Click to start', this.canvasWidth / 2, this.canvasHeight / 2);
            }
            
            // 继续动画
            if (!this.gameOver) {
              this.updateGame();
            }
          };
          
          // 初始绘制
          draw();
        })
        .onClick(() => {
          if (!this.gameStarted) {
            this.gameStarted = true;
          } else if (this.gameOver) {
            // 重置游戏
            this.score = 0;
            this.lives = 3;
            this.gameOver = false;
            this.initBricks();
            this.resetBall();
            this.gameStarted = true;
          }
        })
        .gesture(
          Gesture()
            .onPanUpdate((event: GestureEvent) => {
              if (this.gameStarted && !this.gameOver) {
                this.paddleX += event.offsetX;
                // 限制挡板在画布范围内
                if (this.paddleX < 0) {
                  this.paddleX = 0;
                } else if (this.paddleX > this.canvasWidth - this.paddleWidth) {
                  this.paddleX = this.canvasWidth - this.paddleWidth;
                }
              }
            })
        )
        .margin({ top: 20, bottom: 20 })
      
      // 操作说明
      Text('Drag to move the paddle | Click to start/restart')
        .fontSize(14)
        .fontColor('#999999')
        .margin({ top: 10 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Start)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor('#FFFFFF')
  }
}
