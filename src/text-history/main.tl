local handlers = require('text-history.handlers')

Handlers.add(
  'Info',
  Handlers.utils.hasMatchingTag("Action", "Info"),
  handlers.Info
)

Handlers.add(
  'Text-History.Distance',
  Handlers.utils.hasMatchingTag("Action", "Text-History.Distance"),
  handlers.Distance
)

Handlers.add(
  'Text-History.Distance-And-Record',
  Handlers.utils.hasMatchingTag("Action", "Text-History.Distance-And-Record"),
  handlers.DistanceAndRecordAtomic
)
