$plan_eval_debug_flag = false

def debug_print(*args)
  return unless $plan_eval_debug_flag
  puts "debug: #{args.join(' ')}"
end

# parse a literal token or builtin (without using eval)
def parse_literal_or_builtin(token)
  t = token.to_s.strip
  return nil if t == ""

  # quoted string
  if t.start_with?('"') && t.end_with?('"') && t.length >= 2
    return t[1..-2]
  end

  # list literal
  if t.start_with?('[') && t.end_with?(']')
    inner = t[1..-2]
    parts = inner.split(',').map { |p| p.strip }
    return parts.map { |p| eval_string(p) }
  end

  # integer
  if t =~ /\A[+-]?\d+\z/
    return t.to_i
  end

  # float
  if t =~ /\A[+-]?\d*\.\d+\z/
    return t.to_f
  end

  # builtins
  if t == 'len'
    return Proc.new do |arg|
      if arg.is_a?(Array)
        arg.length
      elsif arg.is_a?(String)
        arg.length
      else
        arg.to_s.length
      end
    end
  end

  # fallback: bare token as string
  return t
end

# evaluate a small expression string used by the `eval` plan keyword
def eval_string(expr)
  s = expr.to_s.strip
  return nil if s == ""
  # quoted string
  if s.start_with?('"') && s.end_with?('"') && s.length >= 2
    return s[1..-2]
  end
  # list literal
  if s.start_with?('[') && s.end_with?(']')
    inner = s[1..-2]
    parts = inner.split(',').map { |p| p.strip }
    return parts.map { |p| eval_string(p) }
  end
  # exponentiation ** (left-to-right simple handling)
  if (pos = s.index('**'))
    left = s[0...pos]
    right = s[(pos+2)..-1]
    lval = eval_string(left)
    rval = eval_string(right)
    ld = (lval.is_a?(Numeric) ? lval.to_f : lval.to_s.to_f)
    rd = (rval.is_a?(Numeric) ? rval.to_f : rval.to_s.to_f)
    res = ld ** rd
    if lval.is_a?(Integer) && rval.is_a?(Integer) && res % 1 == 0
      return res.to_i
    end
    return res
  end
  # numeric
  if s =~ /\A[+-]?\d+\z/
    return s.to_i
  end
  if s =~ /\A[+-]?\d*\.\d+\z/
    return s.to_f
  end
  return parse_literal_or_builtin(s)
end

# evaluate a word starting at current_i in plan_words
# returns [evaluated_value, next_index]
def evaluate_word(plan_words, current_i)
  evaluated_word = nil
  next_i = nil

  word = plan_words[current_i]
  debug_print('word:', word)
  next_i = current_i + 1

  case word
  when 'pass'
    next_i = current_i + 1
    evaluated_word = nil

  when 'eval'
    evaluated_word, next_i = evaluate_word(plan_words, current_i + 1)
    if next_i == nil
      evaluated_word = nil
    else
      src = evaluated_word.is_a?(String) ? evaluated_word : evaluated_word.to_s
      evaluated_word = eval_string(src)
    end

  when 'write', 'writeln'
    evaluated_word, next_i = evaluate_word(plan_words, current_i + 1)
    end_line = (word == 'writeln') ? "\n" : ""
    print evaluated_word.to_s + end_line

  when 'times'
    evaluated_word, next_i_after_1 = evaluate_word(plan_words, current_i + 1)
    times_count = evaluated_word.to_i
    times_count.times do
      evaluated_word, next_i = evaluate_word(plan_words, next_i_after_1)
    end

  else
    lit = parse_literal_or_builtin(word)
    if lit.respond_to?(:call)
      callable = lit
      evaluated_word, next_i = evaluate_word(plan_words, current_i + 1)
      if next_i == nil
        evaluated_word = nil
      else
        evaluated_word = callable.call(evaluated_word)
      end
    elsif !lit.nil?
      evaluated_word = lit
      next_i = current_i + 1
    else
      debug_print('Unknown word:', word)
      debug_print('Exiting...')
      evaluated_word = "Unknown word: #{word}"
      next_i = nil
    end
  end

  [evaluated_word, next_i]
end

def evaluate_plan(plan_words)
  current_i = 0
  while current_i < plan_words.length
    evaluated_word, current_i = evaluate_word(plan_words, current_i)
  end
  evaluated_word
end
