import SwiftUI

struct MappingCallouts: View {
 @ObservedObject var model: RemoteModel
 var compact: Bool = false
 var body: some View {
  let columns = Array(repeating:GridItem(.flexible(),spacing:10),count:compact ? 1 : 2)
  return HStack(alignment:.top,spacing:22) {
   devicePanel
    .frame(width:220)
   VStack(alignment:.leading,spacing:14) {
    HStack(alignment:.firstTextBaseline) {
     VStack(alignment:.leading,spacing:4) {
      Text("按键设置").font(.system(size:18,weight:.semibold)).foregroundStyle(Theme.textPrimary)
      Text("选择每个按键在 Mac 上执行的操作").font(.system(size:12)).foregroundStyle(Theme.textSecondary)
     }
     Spacer()
     Text("12 个按键").font(.system(size:11,weight:.medium)).foregroundStyle(Theme.textTertiary)
    }
    LazyVGrid(columns:columns,spacing:10) {
     ForEach(buttons) { spec in
      MappingCalloutCard(spec:spec,model:model).frame(height:86)
     }
    }
   }
   .frame(maxWidth:.infinity,alignment:.topLeading)
  }
  .frame(maxWidth:.infinity,alignment:.topLeading)
 }
 private var devicePanel: some View {
  VStack(spacing:0) {
   HStack(spacing:7) {
    StatusDot(color:model.connected ? Theme.accent : Theme.warn,size:6)
    Text(model.connected ? "设备已连接" : "等待连接").font(.system(size:11,weight:.medium))
     .foregroundStyle(model.connected ? Theme.accent : Theme.warn)
    Spacer()
    Image(systemName:"dot.radiowaves.left.and.right").font(.system(size:11)).foregroundStyle(Theme.textTertiary)
   }
   .padding(.horizontal,16).padding(.top,15)
   Remote3D().frame(width:190,height:365)
    .opacity(model.connected ? 1 : 0.55)
   VStack(spacing:4) {
    Text("小米蓝牙语音遥控器").font(.system(size:12,weight:.semibold)).foregroundStyle(Theme.textPrimary)
    Text("MI REMOTE").font(.system(size:9,weight:.medium,design:.monospaced)).tracking(1.4).foregroundStyle(Theme.textTertiary)
   }
   .padding(.bottom,20)
  }
   .frame(maxWidth:.infinity)
  .background(RoundedRectangle(cornerRadius:16).fill(LinearGradient(colors:[Theme.surfaceRaised,Theme.surface],startPoint:.topLeading,endPoint:.bottomTrailing)))
  .overlay(RoundedRectangle(cornerRadius:16).strokeBorder(Theme.stroke,lineWidth:1))
 }
}

private struct MappingCalloutCard: View {
 let spec: ButtonSpec
 @ObservedObject var model: RemoteModel
 private var learning: Bool { model.learning == spec.id }
 private var canLearn: Bool { model.connected && (model.learning == nil || learning) }
 var body: some View {
  VStack(alignment:.leading,spacing:8) {
   HStack(spacing:8) {
    KeycapIcon(systemName:spec.icon,active:learning)
    Text(spec.title).font(.system(size:13.5,weight:.semibold)).foregroundStyle(Theme.textPrimary)
    Spacer(minLength:6)
    if learning {
     Text("按键中").font(.system(size:11,weight:.medium)).foregroundStyle(Theme.accent)
    } else if model.codes[spec.id] == nil {
     Text("未识别").font(.system(size:11,weight:.medium)).foregroundStyle(Theme.warn)
    }
   }
   HStack(spacing:6) {
    Picker("\(spec.title)映射",selection:Binding(get:{model.mappings[spec.id] ?? "不映射"},set:{model.setMapping(spec.id,$0)})) {
     ForEach(choices) { option in
      Text(option.id == "自定义…" && model.custom[spec.id] != nil ? "自定义 (\(model.custom[spec.id]!.label))" : option.id).tag(option.id)
     }
    }.labelsHidden().font(.system(size:12)).frame(maxWidth:.infinity)
    if model.mappings[spec.id] == "自定义…" {
     Button("修改"){model.capture(spec.id)}.buttonStyle(.link).font(.system(size:11.5))
    }
    Button { model.learn(spec.id) } label: { Text(learning ? "按键中" : "识别") }
     .buttonStyle(CalloutActionStyle(active:learning))
     .disabled(!canLearn)
     .opacity(canLearn ? 1 : 0.4)
   }

  }
  .padding(.horizontal,12).padding(.vertical,9)
  .frame(maxWidth:.infinity,maxHeight:.infinity,alignment:.leading)
  .background(RoundedRectangle(cornerRadius:Theme.radiusCard)
   .fill(learning ? Theme.accent.opacity(0.08) : Theme.surface))
  .overlay(RoundedRectangle(cornerRadius:Theme.radiusCard)
   .strokeBorder(learning ? Theme.accent.opacity(0.45) : Theme.stroke,lineWidth:1))
  .animation(.easeInOut(duration:0.2),value:model.learning)
 }
}

private struct CalloutActionStyle: ButtonStyle {
 var active: Bool = false
 func makeBody(configuration: Configuration) -> some View {
  configuration.label
   .font(.system(size:11.5,weight:.medium))
   .foregroundStyle(active ? Theme.accent : Theme.textSecondary)
   .frame(width:52,height:24)
   .background(RoundedRectangle(cornerRadius:6)
    .fill(active ? Theme.accent.opacity(0.12) : Theme.surfaceRaised.opacity(0.8)))
   .overlay(RoundedRectangle(cornerRadius:6)
    .strokeBorder(active ? Theme.accent.opacity(0.4) : Theme.stroke,lineWidth:1))
   .opacity(configuration.isPressed ? 0.78 : 1)
   .animation(.easeOut(duration:0.1),value:configuration.isPressed)
 }
}
