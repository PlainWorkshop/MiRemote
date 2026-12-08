import AppKit
import SwiftUI

// One palette and type scale for the whole window; every view reads from here
// instead of repeating literal colours.
enum Theme {
 static let canvas = Color(red:0.055,green:0.071,blue:0.082)
 static let canvasTop = Color(red:0.075,green:0.094,blue:0.110)
 static let canvasBottom = Color(red:0.035,green:0.045,blue:0.055)
 static let stageTop = Color(red:0.108,green:0.129,blue:0.145)
 static let stageBottom = Color(red:0.063,green:0.078,blue:0.090)
 static let surface = Color(red:0.086,green:0.106,blue:0.120)
 static let surfaceRaised = Color(red:0.110,green:0.133,blue:0.150)
 static let stroke = Color.white.opacity(0.075)
 static let strokeStrong = Color.white.opacity(0.14)

 static let textPrimary = Color(red:0.910,green:0.929,blue:0.937)
 static let textSecondary = Color.white.opacity(0.62)
 static let textTertiary = Color.white.opacity(0.40)

 static let accent = Color(red:0.32,green:0.82,blue:0.57)
 static let warn = Color(red:0.95,green:0.67,blue:0.34)
 static let connector = Color(red:0.55,green:0.73,blue:0.66)
 static let meterIdle = Color.white.opacity(0.13)

 static let canvasNS = NSColor(calibratedRed:0.055,green:0.071,blue:0.082,alpha:1)

 static let radiusCard: CGFloat = 10
 static let cardWidth: CGFloat = 270
 static let cardHeight: CGFloat = 84
}

enum Tone {
 case accent, warn, muted

 var color: Color {
  switch self {
  case .accent: return Theme.accent
  case .warn: return Theme.warn
  case .muted: return Theme.textTertiary
  }
 }
}

struct StatusDot: View {
 var color: Color
 var size: CGFloat = 7
 var body: some View {
  Circle().fill(color).frame(width:size,height:size)
   .animation(.easeInOut(duration:0.25),value:color)
 }
}

struct StatusPill: View {
 let text: String
 var tone: Tone = .muted
 var body: some View {
  Text(text)
   .font(.system(size:11.5,weight:.medium))
   .foregroundStyle(tone.color)
   .padding(.horizontal,7)
   .padding(.vertical,2.5)
   .background(Capsule().fill(tone.color.opacity(0.12)))
   .animation(.easeInOut(duration:0.2),value:tone == .accent)
 }
}

struct LevelMeter: View {
 var level: Double
 var segments: Int = 12
 var body: some View {
  GeometryReader { geo in
   let gap: CGFloat = 2
   let barWidth = max(1,(geo.size.width-gap*CGFloat(segments-1))/CGFloat(segments))
   HStack(alignment:.bottom,spacing:gap) {
    ForEach(0..<segments,id:\.self) { index in
     let threshold = Double(index+1)/Double(segments)
     let lit = level >= threshold-0.0001
     let height = 6+CGFloat(index)/CGFloat(max(segments-1,1))*(geo.size.height-6)
     RoundedRectangle(cornerRadius:1.5)
      .fill(lit ? Theme.accent : Theme.meterIdle)
      .frame(width:barWidth,height:height)
    }
   }
   .frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.bottomLeading)
  }
  .animation(.easeOut(duration:0.12),value:level)
 }
}

struct QuietButtonStyle: ButtonStyle {
 var tint: Color = Theme.textSecondary
 var attention: Bool = false
 func makeBody(configuration: Configuration) -> some View {
  configuration.label
   .font(.system(size:12,weight:.medium))
   .foregroundStyle(attention ? tint : Theme.textSecondary)
   .padding(.horizontal,11)
   .frame(height:26)
   .background(
    RoundedRectangle(cornerRadius:7)
     .fill(configuration.isPressed ? Theme.surfaceRaised : Theme.surfaceRaised.opacity(0.55))
   )
   .overlay(
    RoundedRectangle(cornerRadius:7)
     .strokeBorder(attention ? tint.opacity(0.18) : Theme.stroke,lineWidth:1)
   )
   .opacity(configuration.isPressed ? 0.82 : 1)
   .animation(.easeOut(duration:0.12),value:configuration.isPressed)
 }
}

struct KeycapIcon: View {
 let systemName: String
 var active: Bool = false
 var body: some View {
  RoundedRectangle(cornerRadius:8)
   .fill(active ? Theme.accent.opacity(0.14) : Theme.surfaceRaised)
   .overlay(RoundedRectangle(cornerRadius:8)
    .strokeBorder(active ? Theme.accent.opacity(0.45) : Theme.strokeStrong,lineWidth:1))
   .overlay(Image(systemName:systemName).font(.system(size:12.5,weight:.medium))
    .foregroundStyle(active ? Theme.accent : Theme.textSecondary))
   .frame(width:26,height:26)
 }
}

struct SectionLabel: View {
 let text: String
 var body: some View {
  Text(text)
   .font(.system(size:12,weight:.semibold))
   .foregroundStyle(Theme.textSecondary)
   .padding(.leading,2)
 }
}