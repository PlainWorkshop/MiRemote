import Foundation
import CoreBluetooth

final class RemoteBattery: NSObject, CBCentralManagerDelegate, CBPeripheralDelegate {
 private(set) var percent: Int?
 private(set) var connected = false
 private(set) var checkedAt: Date?
 var onUpdate: (() -> Void)?
 private let remoteService = CBUUID(string: ATVVProtocol.serviceUUID)
 private let batteryService = CBUUID(string: "180F")
 private let batteryLevel = CBUUID(string: "2A19")
 private var central: CBCentralManager?
 private var remote: CBPeripheral?
 private var timeout: Timer?
 private var running = false

 func refresh() {
  guard !running else { return }
  running = true
  timeout = Timer.scheduledTimer(withTimeInterval: 15, repeats: false) { [weak self] _ in self?.finish(nil, connected: false) }
  if let central { centralManagerDidUpdateState(central) }
  else { central = CBCentralManager(delegate: self, queue: .main) }
 }
 func centralManagerDidUpdateState(_ central: CBCentralManager) {
  guard running else { return }
  guard central.state == .poweredOn else {
   if central.state != .unknown && central.state != .resetting { finish(nil, connected: false) }
   return
  }
  let matches = central.retrieveConnectedPeripherals(withServices: [remoteService])
   .filter { ($0.name ?? "").contains("小米蓝牙语音遥控器") }
  guard matches.count == 1, let device = matches.first else { finish(nil, connected: false); return }
  remote = device; device.delegate = self
  central.connect(device)
 }
 func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
  guard running, remote === peripheral else { return }
  peripheral.discoverServices([batteryService])
 }
 func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
  if remote === peripheral { finish(nil, connected: false) }
 }
 func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
  if remote === peripheral { finish(nil, connected: false) }
 }
 func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
  guard running, remote === peripheral else { return }
  guard error == nil, let service = peripheral.services?.first(where: { $0.uuid == batteryService }) else { finish(nil, connected: true); return }
  peripheral.discoverCharacteristics([batteryLevel], for: service)
 }
 func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
  guard running, remote === peripheral else { return }
  guard error == nil, let level = service.characteristics?.first(where: { $0.uuid == batteryLevel }) else { finish(nil, connected: true); return }
  peripheral.readValue(for: level)
 }
 func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
  guard running, remote === peripheral, characteristic.uuid == batteryLevel else { return }
  finish(error == nil ? Self.decodeLevel(characteristic.value) : nil, connected: true)
 }
 static func decodeLevel(_ data: Data?) -> Int? {
  guard let data, data.count == 1, let value = data.first, value <= 100 else { return nil }
  return Int(value)
 }
 private func finish(_ value: Int?, connected: Bool) {
  guard running else { return }
  running = false; timeout?.invalidate(); timeout = nil
  let device = remote; remote = nil
  if let device { central?.cancelPeripheralConnection(device) }
  self.connected = connected; percent = value; checkedAt = Date()
  onUpdate?()
 }
}
