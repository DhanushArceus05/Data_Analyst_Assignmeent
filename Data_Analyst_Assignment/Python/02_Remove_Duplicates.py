def remove_duplicate_chars(input_string):
    result = ""
    for char in input_string:
        if char not in result:
            result += char
    return result

if __name__ == "__main__":
    print(remove_duplicate_chars("hello world"))
    print(remove_duplicate_chars("aabbcc"))
