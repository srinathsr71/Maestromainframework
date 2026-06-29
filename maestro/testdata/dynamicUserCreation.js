const numbers = "0123456789";

// Name: User + 2 digits

output.name = `User${Math.floor(10 + Math.random() * 90)}`;

// Phone: 8 digits starting with 9

output.phone = `9${Math.floor(1000000 + Math.random() * 9000000)}`;

// Email

const timestamp = Date.now();
output.email = `user${timestamp}@spacebox.com.hk`;

// Password: 4 letters + 3 numbers

const letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz";

let passwordLetters = "";
for (let i = 0; i < 4; i++) {
    passwordLetters += letters.charAt(
        Math.floor(Math.random() * letters.length)
    );
}

let passwordNumbers = "";
for (let i = 0; i < 3; i++) {
    passwordNumbers += numbers.charAt(
        Math.floor(Math.random() * numbers.length)
    );
}

output.password = passwordLetters + passwordNumbers;

