import SwiftUI

enum GameMove: CaseIterable {
    case paper, scissors, rock
    
    //emoji для отображения ходов
    var emoji: String {
        switch self {
        case .rock: return "🗿"
        case .paper: return "📃"
        case .scissors: return "✂️"
        }
    }
    
    //определение победителя
    func beats(_ other: GameMove) -> Bool {
        switch (self, other) {
        case (.rock, .scissors): return true
        case (.paper, .rock): return true
        case (.scissors, .paper): return true
        default: return false
        }
    }
}

@main
struct RockPaperScissorsApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        NavigationView {
            WelcomeScreen()
        }
    }
}

struct WelcomeScreen: View {
    var body: some View {
        ZStack {
            Image("image")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            VStack {
                // заголовок
                Text("Welcome to\n the game")
                    .font(.system(size: 54).bold())
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.top, 120)
                
                Spacer()
                
                // кнопки выбора режима игры
                VStack(spacing: 16) {
                    NavigationLink(destination: GameScreen()) {
                        GameButton(title: "Single Player", color: .purple)
                    }
                    
                    NavigationLink(destination: GameScreen()) {
                        GameButton(title: "Multi Player", color: .purple)
                    }
                }
                .padding(.vertical, 6)
             }
        }
    }
}

struct GameScreen: View {
    //состояния игры
    @State private var playerScore = 0
    @State private var opponentScore = 0
    @State private var currentRound = 1
    
    @State private var playerChoice: GameMove? = nil
    @State private var opponentChoice: GameMove? = nil
    @State private var isOpponentThinking = false
    @State private var gameResult: String? = nil
    
    var body: some View {
        VStack {
            //основной текст
            if playerChoice == nil {
                Text("Take your pick")
                    .font(.system(size: 54)).bold()
                    .multilineTextAlignment(.center)
            } else if isOpponentThinking {
                Text("Your opponent is thinking")
                    .font(.system(size: 54)).bold()
                    .multilineTextAlignment(.center)
            } else {
                Text("\(gameResult ?? "")")
                    .font(.system(size: 54)).bold()
                    .multilineTextAlignment(.center)
                    .foregroundColor(resultColor)
            }
            
            //отображение счета
            Text("Score: \(playerScore) - \(opponentScore)")
                .font(.system(size: 17))
                .foregroundColor(.purple)
            
            Spacer()
            
            //выбор хода или отображения результата
            if playerChoice == nil {
                //варианты выбора
                VStack(spacing: 12) {
                    ForEach(GameMove.allCases, id: \.self) { move in
                        MoveOption(move: move) {
                            playerMadeChoice(move)
                        }
                    }
                }
                .padding(.horizontal)
            } else if isOpponentThinking {
                //индикатор загрузки
                ProgressView()
                    .scaleEffect(2.0)
                    .padding()
            } else {
                //результаты обоих игроков
                ZStack {
                    //левый
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 4)
                        .background(Color(.systemGray6))
                        .frame(width: 200, height: 140)
                        .overlay(
                            Text(playerChoice!.emoji)
                                .font(.system(size: 80))
                        )
                        .offset(x: -75, y: -50)
                    
                    //правый
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(Color.white, lineWidth: 4)
                        .background(Color(.systemGray6))
                        .frame(width: 200, height: 140)
                        .overlay(
                            Text(opponentChoice!.emoji)
                                .font(.system(size: 80))
                        )
                        .offset(x: 75, y: 40)
                }

                .padding(.horizontal, 24)
            }
            
            Spacer()
            
            //кнопка для следующего действия
            if playerChoice != nil {
                Button("I changed my mind") {
                    startNewRound()
                }
                .font(.system(size: 16))
                .foregroundColor(.white)
                .frame(maxWidth: 358, minHeight: 50)
                .background(Color(.systemPurple))
                .cornerRadius(12)
                .padding(.horizontal)
            }
        }
        .navigationTitle("Round#\(currentRound)")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    //цвет текста результата
    private var resultColor: Color {
        switch gameResult {
        case "Win!": return .green
        case "Lose": return .red
        case "Tie!": return .orange
        default: return .black
        }
    }
    
    //выбора игрока
    private func playerMadeChoice(_ move: GameMove) {
        playerChoice = move
        isOpponentThinking = true
        
        //ожидание опонента
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            opponentChoice = GameMove.allCases.randomElement()!
            isOpponentThinking = false
            calculateResult()
        }
    }
    
    //расчет результата
    private func calculateResult() {
        guard let player = playerChoice, let opponent = opponentChoice else { return }
        
        if player == opponent {
            gameResult = "Tie!"
        } else if player.beats(opponent) {
            gameResult = "Win!"
            playerScore += 1
        } else {
            gameResult = "Lose"
            opponentScore += 1
        }
    }
    
    //начало нового раунда
    private func startNewRound() {
        currentRound += 1
        playerChoice = nil
        opponentChoice = nil
        gameResult = nil
    }
}

//кнопка для экрана приветствия
struct GameButton: View {
    let title: String
    let color: Color
    
    var body: some View {
        Text(title)
            .font(.system(size: 16))
            .foregroundColor(.white)
            .frame(maxWidth: 358, minHeight: 50)
            .background(color)
            .cornerRadius(10)
            .padding(.horizontal)
      }
}

//стиль для кнопок игры
struct GameButtonStyle: ButtonStyle {
    let color: Color
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(color)
            .cornerRadius(10)
    }
}

//вариант хода для выбора
struct MoveOption: View {
    let move: GameMove
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                Text(move.emoji)
                    .font(.system(size: 80))
                    .multilineTextAlignment(.center)
             }
            .padding()
            .background(Color(.systemGray6))
            .cornerRadius(10)
        }
    }
}

//результата хода
struct MoveResult: View {
    let move: GameMove
    let label: String
    
    var body: some View {
        VStack {
            Text(move.emoji)
                .font(.system(size: 80))
                .multilineTextAlignment(.center)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(width: 342, height: 128)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}
