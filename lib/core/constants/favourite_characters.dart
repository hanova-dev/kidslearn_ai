/// Famous cartoon characters a parent can pick as the story's hero on Create story (decision 042).
class FavouriteCharacters {
  // ── The list (change names here; the screen and tests follow) ──
  static const List<String> all = [
    'Doraemon',
    'Pikachu',
    'Peppa Pig',
    'Mickey Mouse',
    'SpongeBob',
    'Tom and Jerry',
    'Motu Patlu',
    'Chhota Bheem',
    'Bluey',
    'Elsa',
    'Simba',
    'Winnie the Pooh',
    'Masha',
    'Dora',
    'Oggy',
    'Olaf',
  ];

  // ── A fixed look per character, so every picture draws the same friend ──
  /// Never the name itself: FLUX writes names as text in pictures (decision 021).
  static const Map<String, String> looks = {
    'Doraemon':
        'a round blue robot cat with a big white face and white belly, no '
        'ears, a round red nose, thin whiskers, a red collar with a small '
        'yellow bell, and a white half-circle pocket on the belly',
    'Pikachu':
        'a small chubby yellow creature with long pointed ears with black '
        'tips, round red cheeks, small black eyes and a zigzag lightning tail',
    'Peppa Pig':
        'a pink pig girl standing on two legs, with a round snout on the '
        'side of her head, small round ears, rosy cheeks and a red dress',
    'Mickey Mouse':
        'a cheerful black cartoon rodent with two big round black ears, a '
        'peach face, red shorts with two white buttons, white gloves and big '
        'yellow shoes',
    'SpongeBob':
        'a bright yellow square sea sponge with big blue eyes, a wide smile '
        'with two front teeth, square brown shorts, a white shirt and a red tie',
    'Tom and Jerry':
        'two friends: a tall grey-blue cat with white paws and a white belly, '
        'and a small light-brown rodent with big round ears',
    'Motu Patlu':
        'two friends: a round, chubby man in a red shirt and white trousers, '
        'and a thin man with a small moustache in a blue shirt',
    'Chhota Bheem':
        'a strong little boy with brown skin, black hair tied in a small top '
        'knot, an orange dhoti and a brown cloth across his chest',
    'Bluey':
        'a playful puppy girl with light blue fur, a darker blue back, a '
        'pale cream face and belly, and pointy ears',
    'Elsa':
        'a kind young woman with a long platinum-blonde side braid and a '
        'sparkly light-blue ice dress with a long see-through cape',
    'Simba':
        'a young golden lion cub with a small tuft of red-brown hair on his '
        'head, a cream belly and big friendly eyes',
    'Winnie the Pooh':
        'a round honey-gold teddy bear wearing a short red top and no trousers',
    'Masha':
        'a small cheeky girl with big green eyes, a pink headscarf and a pink '
        'dress',
    'Dora':
        'a cheerful girl with short dark-brown hair in a bob, a pink T-shirt, '
        'orange shorts and a purple backpack',
    'Oggy':
        'a plump blue cat with a white belly, a long tail and big round eyes',
    'Olaf':
        'a friendly snowman with a carrot nose, twig arms, three black coal '
        'buttons and a tuft of twig hair',
  };

  /// The look line for [name], or '' when the name is not in the list.
  static String lookOf(String name) {
    return looks[name] ?? '';
  }
}
