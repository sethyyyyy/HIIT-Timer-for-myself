import SwiftUI
import AVFoundation
import Combine

struct ContentView: View {

    // MARK: Settings

    var activeTime: Int {
        workoutMode ? 60 : 30
    }

    let restTime = 30

    // MARK: State

    @State private var timeRemaining = 30
    @State private var isPaused = true
    @State private var isActivePhase = true
    @State private var soundEnabled = true
    @State private var workoutMode = false
    @State private var workoutFinished = false

    // Workout tracking
    @State private var currentSet = 1
    @State private var currentExercise = 1
    let totalSets = 4
    let exercisesPerSet = 4

    @State private var player: AVAudioPlayer?

    // MARK: Timer

    let timer = Timer.publish(every: 1, on: .main, in: .common)
        .autoconnect()

    // MARK: Computed UI

    var totalTime: Int {
        isActivePhase ? activeTime : restTime
    }

    var phaseLabel: String {
        isActivePhase ? "ACTIVE" : "REST"
    }

    var phaseColor: Color {
        isActivePhase ? .yellow : .blue
    }

    var progress: Double {
        guard totalTime > 0 else { return 0 }
        return Double(timeRemaining) / Double(totalTime)
    }

    // MARK: Body

    var body: some View {

        ZStack {
            Color.black.ignoresSafeArea()

            if workoutFinished {

                VStack {
                    Text("Workout Complete!")
                        .font(.largeTitle)
                        .foregroundStyle(.white)

                    Button("Restart") {
                        resetTimer()
                    }
                    .padding()
                    .buttonStyle(.borderedProminent)
                }

            } else {

                VStack(spacing: 25) {

                    // MODE TOGGLE
                    VStack(spacing: 5) {
                        HStack {
                            Text("30s").foregroundStyle(.white)
                            Spacer()
                            Text("60s").foregroundStyle(.white)
                        }
                        .font(.headline)

                        Toggle("", isOn: $workoutMode)
                            .labelsHidden()
                    }
                    .padding(.horizontal, 50)
                    .padding(.top, 10)

                    // SET INFO
                    if workoutMode {
                        VStack {
                            Text("Set \(currentSet)/\(totalSets)")
                            Text("Exercise \(currentExercise)/\(exercisesPerSet)")
                        }
                        .foregroundStyle(.white)
                    }

                    // LABEL
                    Text(phaseLabel)
                        .font(.largeTitle)
                        .foregroundStyle(.white)

                    // TIMER
                    ZStack {
                        Circle()
                            .stroke(Color.gray.opacity(0.4), lineWidth: 12)

                        Circle()
                            .trim(from: 0, to: progress)
                            .stroke(phaseColor,
                                    style: StrokeStyle(lineWidth: 12, lineCap: .round))
                            .rotationEffect(.degrees(-90))

                        Text("\(timeRemaining)s")
                            .font(.system(size: 60, weight: .bold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 300, height: 300)

                    // SOUND
                    Toggle("Sound", isOn: $soundEnabled)
                        .foregroundStyle(.white)
                        .padding(.horizontal)

                    // BUTTONS
                    HStack(spacing: 20) {
                        Button("Start") { isPaused = false }
                        Button("Pause") { isPaused = true }
                        Button("Quit") { resetTimer() }
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .onAppear { loadSound() }
        .onReceive(timer) { _ in updateTimer() }

        // FIX: full reset on toggle
        .onChange(of: workoutMode) { _, _ in
            resetMode()
        }
    }

    // MARK: Timer Logic

    func updateTimer() {

        guard !isPaused else { return }

        if timeRemaining > 0 {
            timeRemaining -= 1
            return
        }

        playSound()
        switchPhase()
    }

    func switchPhase() {

        if isActivePhase {

            // WORK → REST
            isActivePhase = false
            timeRemaining = restTime

        } else {

            // REST → WORK
            isActivePhase = true
            timeRemaining = activeTime

            if workoutMode {

                currentExercise += 1

                if currentExercise > exercisesPerSet {
                    currentExercise = 1
                    currentSet += 1

                    if currentSet > totalSets {
                        workoutFinished = true
                        isPaused = true
                        playSound()
                    }
                }
            }
        }
    }

    // MARK: Reset

    func resetTimer() {
        isPaused = true
        isActivePhase = true
        workoutFinished = false

        currentSet = 1
        currentExercise = 1

        timeRemaining = activeTime
    }

    func resetMode() {
        isPaused = true
        isActivePhase = true
        workoutFinished = false

        currentSet = 1
        currentExercise = 1

        timeRemaining = activeTime
    }

    // MARK: Sound

    func loadSound() {
        guard let url = Bundle.main.url(forResource: "ding", withExtension: "mp3") else { return }

        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
        } catch {
            print("Failed to load sound")
        }
    }

    func playSound() {
        guard soundEnabled else { return }
        player?.play()
    }
}

#Preview {
    ContentView()
}
//import SwiftUI
//import AVFoundation
//import Combine
//
//struct ContentView: View {
//
//    // Timer Settings
//    var activeTime: Int {
//        workoutMode ? 60 : 30
//    }
//    let restTime = 30
//
//    // States
//
//    @State private var timeRemaining = 30
//    @State private var isPaused = true
//    @State private var isActivePhase = true
//    @State private var soundEnabled = true
//    @State private var workoutMode = false
//    @State private var workoutFinished = false
//    //false = 30s mode, true = 60s mode
//    
//    //**60s settings**
//    @State private var currentSet = 1
//    @State private var currentExercise = 1
//    let totalSets = 4
//    let exercisesPerSet = 4
//
//
//    @State private var player: AVAudioPlayer?
//
//    let timer = Timer.publish(every: 1,
//                              on: .main,
//                              in: .common)
//        .autoconnect()
//    var totalTime: Int {
//        isActivePhase ? activeTime : restTime
//    }
//    var phaseLabel: String {
//        isActivePhase ? "ACTIVE" : "REST"
//    }
//    var phaseColor: Color {
//        isActivePhase ? .yellow : .blue
//    }
//    var progress: Double {
//        Double(timeRemaining) / Double(totalTime)
//    }
//    var body: some View {
//
//        ZStack {
//
//            Color.black.ignoresSafeArea()
//
//            if workoutFinished {
//
//                VStack {
//
//                    Text("Workout Complete!")
//
//                        .font(.largeTitle)
//
//                        .foregroundStyle(.white)
//
//                }
//
//            } else {
//
//                VStack(spacing: 25) {
//
//                    // MODE TOGGLE
//
//                    VStack(spacing: 5) {
//
//                        HStack {
//
//                            Text("30s")
//
//                            Spacer()
//
//                            Text("60s")
//
//                        }
//
//                        .foregroundStyle(.white)
//
//                        .font(.headline)
//
//                        Toggle("", isOn: $workoutMode)
//
//                            .labelsHidden()
//
//                    }
//
//                    .padding(.horizontal, 50)
//
//                    .padding(.top, 10)
//
//                    // SET INFO
//
//                    if workoutMode {
//
//                        VStack(spacing: 10) {
//
//                            Text("Set \(currentSet)/\(totalSets)")
//
//                            Text("Exercise \(currentExercise)/\(exercisesPerSet)")
//
//                        }
//
//                        .foregroundStyle(.white)
//
//                    }
//
//                    // TIMER LABEL
//
//                    Text(phaseLabel)
//
//                        .font(.largeTitle)
//
//                        .foregroundStyle(.white)
//
//                    // CIRCLE
//
//                    ZStack {
//
//                        Circle()
//
//                            .stroke(Color.gray.opacity(0.4), lineWidth: 12)
//
//                        Circle()
//
//                            .trim(from: 0, to: progress)
//
//                            .stroke(phaseColor,
//
//                                     style: StrokeStyle(lineWidth: 12, lineCap: .round))
//
//                            .rotationEffect(.degrees(-90))
//
//                        Text("\(timeRemaining)s")
//
//                            .font(.system(size: 60, weight: .bold))
//
//                            .foregroundStyle(.white)
//
//                    }
//
//                    .frame(width: 300, height: 300)
//
//                    // SOUND
//
//                    Toggle("Sound", isOn: $soundEnabled)
//
//                        .foregroundStyle(.white)
//
//                        .padding(.horizontal)
//
//                    // BUTTONS
//
//                    HStack(spacing: 20) {
//
//                        Button("Start") { isPaused = false }
//
//                        Button("Pause") { isPaused = true }
//
//                        Button("Quit") { resetTimer() }
//
//                    }
//
//                    .buttonStyle(.borderedProminent)
//
//                }
//
//            }
//
//        }
//
//        .onAppear { loadSound() }
//
//        .onReceive(timer) { _ in updateTimer() }
//
//        .onChange(of: workoutMode) { _ in resetMode() }
//
//    }
//
//    // MARK: Timer Logic
//
//    func updateTimer() {
//
//        guard !isPaused else { return }
//
//        if timeRemaining > 0 {
//            timeRemaining -= 1
//        }
//        else {
//            playSound()
//            switchPhase()
//        }
//    }
//
//    func resetTimer() {
//        isPaused = true
//        isActivePhase = true
//        timeRemaining = activeTime
//        currentSet = 1
//        currentExercise = 1
//        workoutFinished = false
//    }
//
//    // MARK: Sound
//
//    func loadSound() {
//
//        guard let url = Bundle.main.url(
//            forResource: "ding",
//            withExtension: "mp3"
//        ) else { return }
//
//        do {
//            player = try AVAudioPlayer(contentsOf: url)
//            player?.prepareToPlay()
//        }
//        catch {
//            print("Failed to load sound")
//        }
//    }
//
//    func playSound() {
//        guard soundEnabled else { return }
//        player?.play()
//    }
//    func resetMode() {
//        isPaused = true
//        isActivePhase = true
//        workoutFinished = false
//        currentSet = 1
//        currentExercise = 1
//        timeRemaining = activeTime
//    }
//    func switchPhase() {
//        if isActivePhase {
//            //Work to rest
//            isActivePhase = false
//            timeRemaining = restTime
//            
//        } else {
//            //Rest to Work
//            isActivePhase = true
//            if workoutMode {
//                currentExercise += 1
//                if currentExercise > exercisesPerSet {
//                        currentExercise = 1
//                        currentSet += 1
//                        if currentSet > totalSets {
//                            isPaused = true
//                            workoutFinished = true
//                            playSound()
//                            }
//                    }
//                }
//            }
//            timeRemaining = activeTime
//            }
//        }
//
//
//#Preview {
//    ContentView()
//}
//
//////
//////  ContentView.swift
//////  HIIT Timer
//////
//////  Created by Seth Wilkinson on 6/16/26.
//////
////
////import SwiftUI
////
////struct ContentView: View {
////    //this is for abs timer
////    @State private var activeTime = 30
////    @State private var restTime = 30
////    @State private var isRunning = false
////    @State private var isResting = false
////    @State private var soundEnabled = true
////    var body: some View {
////        VStack {
////            Text("\(activeTime)")
////            Button("Start") {
////                startTimer()
////            }
////            Button("Pause") { }
////            Button("Volume On/Off") { }
////        }
////        .padding()
////    func startActiveTimer() {
////        activeTime -= 1
////    }
////    }
////}
////
////#Preview {
////    ContentView()
////}
