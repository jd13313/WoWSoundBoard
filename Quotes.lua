-- Your catchphrases. Edit this file, then /reload in game.
--
-- Each category is a column on the board. Each line is one button:
--   label   = text on the button (optional, defaults to the phrase)
--   text    = what your character says (optional, for an emote-only button)
--   emote   = emote name without the slash, e.g. "flex", "roar" (optional)
--   channel = "YELL" (default), "SAY", "PARTY", "RAID" or "EMOTE" (custom /me)
--
-- A category's "key" is what you type for a random pick: /sb battle

local _, ns = ...

ns.categories = {
  {
    key = "arrival",
    name = "Arrival",
    entries = {
      { label = "Have No Fear",  emote = "flex",   text = "Have no fear, Big Alf is here!" },
      { label = "Hold Fast",     emote = "charge", text = "Hold fast! Help is here, and it is BIG!" },
      { label = "Hungry Fists",  emote = "roar",   text = "Big Alf's fists hunger for villainy!" },
      { label = "Fear Not",      emote = "salute", text = "Fear not, citizens! Big Alf has arrived!" },
    },
  },
  {
    key = "battle",
    name = "Battle",
    entries = {
      { label = "Mighty Biceps", emote = "charge", text = "By my mighty biceps, CHARGE!" },
      { label = "Strikes Again", emote = "roar",   text = "Big Alf strikes again!" },
      { label = "Your Own Size", emote = "point",  text = "Pick on someone your own size... like Big Alf!" },
      { label = "Hungry Fists",  emote = "roar",   text = "Big Alf's fists hunger for villainy!" },
    },
  },
  {
    key = "victory",
    name = "Victory",
    entries = {
      { label = "Side of Alf",   emote = "victory", text = "Justice is served, with a side of Alf!" },
      { label = "Saves the Day", emote = "cheer",   text = "Big Alf save the day!" },
    },
  },
  {
    key = "brag",
    name = "Brag",
    entries = {
      { label = "Here I Am",     emote = "bow",  text = "Why yes, that is Big Alf himself! Here I am!" },
      { label = "The Legend",    emote = "flex", text = "Gaze upon the myth. The legend. The man. BIG ALF!" },
    },
  },
}
