def process(items):
    result = []
    for item in items:
        result.append(item)
    return result

x = process([1, 2, 3])

##########: line=2

def process(items):
    # result = []
    # for item in items:
    #     result.append(item)
    # return result

x = process([1, 2, 3])

##########: line=4

def process(items):
    result = []
    for item in items:
        # result.append(item)
    return result

x = process([1, 2, 3])
