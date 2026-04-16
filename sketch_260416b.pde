// ── 게임 상태 ──────────────────────────
int gameState = 0;
int fliesCaught = 0;

// ── 카멜레온 ───────────────────────────
float cx = 400, cy = 400, cd = 100;
float cSpeed = 4;
color chameleonColor = color(100, 200, 70);

// ── 파리 배열 (5마리) ──────────────────
int numFlies = 5;
float[] fx = new float[numFlies];
float[] fy = new float[numFlies];
float[] fvx = new float[numFlies]; 
float[] fvy = new float[numFlies]; 
boolean[] flyDead = new boolean[numFlies];
int[] deadTimer = new int[numFlies];
float fd = 50; // 클릭 판정 범위 (약간 넉넉하게 잡았습니다)

// ── 색깔 물체 배열 ─────────────────────
int numObjects = 5;
float[] objX = new float[numObjects];
float[] objY = new float[numObjects];
float[] objD = new float[numObjects];
color[] objColor = new color[numObjects];

// ── 혀 ────────────────────────────────
boolean tongueOut = false;
float tongueLen = 0;
int tongueTarget = -1; 

// ── 키 입력 ───────────────────────────
boolean keyW, keyA, keyS, keyD;

void setup() {
  size(800, 600);
  for (int i = 0; i < numFlies; i++) resetFly(i);
  for (int i = 0; i < numObjects; i++) resetObject(i, true);
}

void draw() {
  background(210, 210, 210);

  if (gameState == 0) {
    displayStartScreen();
  } else if (gameState == 1) {
    updateAndDrawGame();
  } else if (gameState == 2) {
    displayEndScreen();
  }
}

// ── 마우스 클릭 처리 (핵심 수정 부분) ──────────────────
void mousePressed() {
  if (gameState == 0) {
    gameState = 1;
  } else if (gameState == 1 && !tongueOut) {
    // [수정] 모든 파리를 검사하여 마우스로 클릭한 파리가 있는지 확인
    int clickedIndex = -1;
    for (int i = 0; i < numFlies; i++) {
      if (!flyDead[i]) {
        // 마우스 위치와 파리 사이의 거리 계산
        float d = dist(mouseX, mouseY, fx[i], fy[i]);
        if (d < fd) { // 파리 지름(fd) 안을 클릭했다면
          clickedIndex = i;
          break; // 하나만 잡아도 되니 루프 탈출
        }
      }
    }

    // 파리를 정확히 클릭했을 때만 혀를 발사!
    if (clickedIndex >= 0) {
      tongueOut = true;
      tongueLen = 0;
      tongueTarget = clickedIndex;
    }
  } else if (gameState == 2) {
    restartGame();
  }
}

// ── 게임 메인 로직 ─────────────────────────
void updateAndDrawGame() {
  // 카멜레온 이동
  if (keyW && cy - cd/2 > 0)      cy -= cSpeed;
  if (keyS && cy + cd/2 < height)   cy += cSpeed;
  if (keyA && cx - cd/2 > 0)        cx -= cSpeed;
  if (keyD && cx + cd   < width)     cx += cSpeed;

  // 색깔 물체
  for (int i = 0; i < numObjects; i++) {
    objY[i] += 1.2;
    if (objY[i] > height + 30) resetObject(i, false);
    fill(objColor[i]); noStroke();
    ellipse(objX[i], objY[i], objD[i], objD[i]);
    if (dist(cx, cy, objX[i], objY[i]) < (cd/2 + objD[i]/2)) {
      chameleonColor = objColor[i];
      resetObject(i, false);
    }
  }

  // 파리들
  for (int i = 0; i < numFlies; i++) {
    if (flyDead[i]) {
      drawDeadFly(fx[i], fy[i]);
      deadTimer[i]--;
      if (deadTimer[i] <= 0) { flyDead[i] = false; resetFly(i); }
    } else {
      if (random(1) < 0.03) {
        fvx[i] = random(-2, 2);
        fvy[i] = random(-2, 2);
      }
      fx[i] = constrain(fx[i] + fvx[i], 40, width - 40);
      fy[i] = constrain(fy[i] + fvy[i], 40, height - 40);
      drawAliveFly(fx[i], fy[i]);
    }
  }

  // 혀 애니메이션
  float tongueBaseX = cx + cd * 1.7;
  float tongueBaseY = cy;

  if (tongueOut && tongueTarget >= 0) {
    float targetX = fx[tongueTarget];
    float targetY = fy[tongueTarget];
    float angle = atan2(targetY - tongueBaseY, targetX - tongueBaseX);
    float maxLen = dist(tongueBaseX, tongueBaseY, targetX, targetY);

    tongueLen = min(tongueLen + 20, maxLen);
    float tx = tongueBaseX + cos(angle) * tongueLen;
    float ty = tongueBaseY + sin(angle) * tongueLen;

    stroke(200, 100, 100); strokeWeight(4);
    line(tongueBaseX, tongueBaseY, tx, ty);
    fill(200, 80, 80); noStroke();
    circle(tx, ty, cd * 0.15);

    if (!flyDead[tongueTarget] && dist(tx, ty, targetX, targetY) < fd/2 + cd*0.08) {
      catchFly(tongueTarget);
    }
    if (tongueLen >= maxLen) { tongueOut = false; tongueTarget = -1; }
  }

  drawChameleon(cx, cy, cd, chameleonColor);
  drawUI();
}

// ── 헬퍼 함수들 ───────────────────────
void catchFly(int i) {
  fliesCaught++;
  flyDead[i] = true;
  deadTimer[i] = 35;
  tongueOut = false;
  tongueTarget = -1;
  if (fliesCaught >= 10) gameState = 2;
}

void resetFly(int i) {
  fx[i] = random(80, width - 80);
  fy[i] = random(80, height - 100);
  fvx[i] = random(-1.5, 1.5);
  fvy[i] = random(-1.5, 1.5);
  flyDead[i] = false;
}

void resetObject(int i, boolean fromTop) {
  objX[i] = random(width);
  objY[i] = fromTop ? random(-500, 0) : random(-200, -30);
  objD[i] = random(30, 50);
  colorMode(HSB, 360, 100, 100);
  objColor[i] = color(random(360), 90, 95);
  colorMode(RGB, 255);
}

void restartGame() {
  gameState = 0;
  fliesCaught = 0;
  chameleonColor = color(100, 200, 70);
  tongueOut = false;
  cx = 400; cy = 400;
  for (int i = 0; i < numFlies; i++) resetFly(i);
}

// ── 화면 그리기 관련 (텍스트/UI) ──────────
void displayStartScreen() {
  fill(30); textAlign(CENTER, CENTER);
  textSize(52); text("Chameleon Catch!", width/2, height/2 - 60);
  textSize(22); text("WASD to move / CLICK ON FLY to catch!", width/2, height/2 + 10);
  textSize(18); text("Click anywhere to Start", width/2, height/2 + 55);
}

void displayEndScreen() {
  fill(30); textAlign(CENTER, CENTER);
  textSize(52); text("I'm Full!", width/2, height/2 - 60);
  textSize(22); text("You caught 10 flies!", width/2, height/2 + 10);
  textSize(18); text("Click to Restart", width/2, height/2 + 55);
}

void drawUI() {
  noStroke(); fill(0, 80); rect(10, 10, 220, 90, 12);
  fill(255); textAlign(LEFT, TOP); textSize(20);
  text("Flies caught: " + fliesCaught + " / 10", 24, 22);
  for (int i = 0; i < 10; i++) {
    fill(i < fliesCaught ? color(200, 80, 80) : color(100, 200, 70));
    circle(24 + i * 20, 58, 14);
  }
}

// ── 키보드 입력 처리 ────────────────────
void keyPressed() {
  if (key == 'w' || key == 'W') keyW = true;
  if (key == 's' || key == 'S') keyS = true;
  if (key == 'a' || key == 'A') keyA = true;
  if (key == 'd' || key == 'D') keyD = true;
}
void keyReleased() {
  if (key == 'w' || key == 'W') keyW = false;
  if (key == 's' || key == 'S') keyS = false;
  if (key == 'a' || key == 'A') keyA = false;
  if (key == 'd' || key == 'D') keyD = false;
}

// ── 카멜레온/파리 그리기 (기존과 동일) ──────
void drawChameleon(float x, float y, float d, color col) {
  fill(col); noStroke();
  rect(x - d*0.4, y + d*0.1, d*0.2, d*0.6);
  rect(x + d*0.4, y + d*0.1, d*0.2, d*0.6);
  ellipse(x, y, d*2.2, d*0.7);
  circle(x - d*0.9, y + d*0.1, d*0.5);
  circle(x - d*1.1, y + d*0.3, d*0.4);
  circle(x - d*1.2, y + d*0.5, d*0.25);
  ellipse(x + d*1.1, y - d*0.1, d*0.9, d*0.8);
  arc(x + d*0.75, y - d*0.25, d*1.0, d*1.0, -HALF_PI, HALF_PI, PIE);
  fill(255); circle(x + d*1.2, y - d*0.2, d*0.25);
  fill(0); circle(x + d*1.25, y - d*0.2, d*0.1);
  if (!tongueOut) {
    fill(200, 100, 100); noStroke();
    ellipse(x + d*1.7, y, d*0.8, d*0.05);
    circle(x + d*2.0, y, d*0.15);
  }
}

void drawAliveFly(float x, float y) {
  float s = 20;
  fill(180, 220, 255, 140); stroke(170, 200, 230);
  ellipse(x - s, y - s*0.8, s*2.6, s*1.2);
  ellipse(x + s, y - s*0.8, s*2.6, s*1.2);
  fill(85); stroke(50); ellipse(x, y, s*1.6, s);
  fill(68); stroke(50); circle(x + s*0.9, y, s*0.85);
  fill(200, 50, 0); noStroke();
  ellipse(x+s*1.1, y-s*0.2, s*0.4, s*0.45);
}

void drawDeadFly(float x, float y) {
  float s = 20;
  pushMatrix(); translate(x, y); rotate(radians(20));
  fill(180, 220, 255, 100); stroke(170, 200, 230);
  ellipse(-s*0.6, -s*0.33, s*2.9, s*0.8);
  fill(85); stroke(50); ellipse(0, 0, s*1.6, s);
  fill(130); noStroke(); ellipse(s*1.1, -s*0.2, s*0.4, s*0.45);
  popMatrix();
}
