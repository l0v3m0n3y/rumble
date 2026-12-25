# rumble
api for rumble.com. Rumble is your rights management video platform. Host, distribute and monetize all your professional, social and viral video.
# main
```swift
import Foundation
import rumble

let rumbleCli = Rumble()
let channelVideosList = try await rumbleCli.getChannelVideosList(creatorId: "_c7958618")
print(channelVideosList)
```

# Launch (your script)
```
swift run
```
