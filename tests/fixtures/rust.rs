fn greet(name: &str) {
    println!("Hello, {}", name);
    println!("How are you?");
}

fn double(x: i32) -> i32 {
    let result = x * 2;
    result
}

//////////: line=2

fn greet(name: &str) {
    // println!("Hello, {}", name);
    // println!("How are you?");
}

fn double(x: i32) -> i32 {
    let result = x * 2;
    result
}

//////////: line=7

fn greet(name: &str) {
    println!("Hello, {}", name);
    println!("How are you?");
}

fn double(x: i32) -> i32 {
    // let result = x * 2;
    // result
}
