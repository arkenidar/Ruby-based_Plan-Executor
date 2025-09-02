# extract the words of a plan

def extract_words_from_plan(plan)
  plan_words = []

  plan.each_line do |line|
    line = line.strip
    next if line == ""

    words = line.split(' ')
    words = words.reject { |w| w == '' }

    if (idx = words.index('#'))
      words = words[0...idx]
    end

    plan_words.concat(words)
  end

  plan_words
end

# join the words of a string into a string
def join_string_words(plan_words)
  joined_plan_words = []
  in_string = false
  string = ""

  plan_words.each do |word|
    # start of a string
    if word[0] == '"' && !in_string
      in_string = true
      string = word
      if word[-1] == '"' && word.length >= 2
        in_string = false
        joined_plan_words << string
      end

    # end of a string
    elsif word[-1] == '"' && in_string
      in_string = false
      string += ' ' + word
      joined_plan_words << string

    # middle of a string
    elsif in_string
      string += ' ' + word

    else
      joined_plan_words << word
    end
  end

  joined_plan_words
end

def words_parse(plan_string)
  plan_words = extract_words_from_plan(plan_string)
  join_string_words(plan_words)
end
