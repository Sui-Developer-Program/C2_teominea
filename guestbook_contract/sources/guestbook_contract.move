/// Module: guestbook_contract
module guestbook_contract::guestbook_contract;

use std::string::{String, Self};
const MAX_LENGTH: u64 = 100;
const EInvalidLength: u64 = 1;

public struct Message has store {
    sender: address,
    content: String,
}

public struct Guestbook has key, store {
    id: UID,
    messages: vector<Message>,
    number_of_messages: u64,
}

// Initialize the guestbook: create a new Guestbook object
fun init(ctx: &mut TxContext) {

    let guestbook: Guestbook = Guestbook {
        id: object::new(ctx),
        messages: vector::empty<Message>(),
        number_of_messages: 0,
    };

    sui::transfer::share_object(guestbook);
}


public fun post_message(guestbook: &mut Guestbook, message: Message) {
    // Validate the message length
    let length = string::length(&message.content);
    assert!(length <= MAX_LENGTH && length > 0, EInvalidLength);


    // Add the message to the guestbook
    vector::push_back(&mut guestbook.messages, message);
    // Increment the number of messages
    guestbook.number_of_messages = guestbook.number_of_messages + 1;

}

public fun create_message(message: vector<u8>, ctx: TxContext): Message {
    Message {
        sender: ctx.sender(),
        content: string::utf8(message),
    }
}

/**
    PTB: prima comanda create_message, apoi post_message
    ca sa returnezi o valoare, nu mai adaugi ';' la final

    const [message] = contract -> create_message ("hello")
    post_message("0x123", message)

    daca am un assert care pica (prima comanda da eroare), nu trece mai departe
    => tranzactia esueaza 

	sui client switch --env your_address
	sui client publish --gas-budget 150000000
*/