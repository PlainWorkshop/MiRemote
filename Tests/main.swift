import Foundation

func check(_ data: Data?, _ expected: Int?) {
 let result = RemoteBattery.decodeLevel(data)
 guard result == expected else { fatalError("battery \(String(describing: data)): expected \(String(describing: expected)), got \(String(describing: result))") }
}
check(Data([100]), 100)
check(Data([99]), 99)
check(Data([50]), 50)
check(Data([0]), 0)
check(Data([101]), nil)
check(Data(), nil)
check(Data([98, 1]), nil)
check(nil, nil)
print("电量解析检查通过")
