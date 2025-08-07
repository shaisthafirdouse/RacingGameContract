module shaistha_addr::RacingGame {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::timestamp;

    /// Struct representing a racing competition
    struct RaceCompetition has store, key {
        entry_fee: u64,          // Entry fee required to join the race
        total_prize_pool: u64,   // Total accumulated prize money
        max_participants: u64,   // Maximum number of racers allowed
        current_participants: u64, // Current number of registered racers
        race_start_time: u64,    // When the race begins
        is_active: bool,         // Whether the race is accepting participants
        winner_address: address, // Address of the race winner (default: @0x0)
    }

    /// Struct representing a racer's registration
    struct RacerRegistration has store, key {
        race_owner: address,     // Address of the race organizer
        entry_paid: u64,         // Amount paid as entry fee
        registration_time: u64,  // Time when racer registered
        is_registered: bool,     // Registration status
    }

    /// Function to create a new racing competition
    public fun create_race(
        organizer: &signer, 
        entry_fee: u64, 
        max_participants: u64, 
        race_duration_hours: u64
    ) {
        let race = RaceCompetition {
            entry_fee,
            total_prize_pool: 0,
            max_participants,
            current_participants: 0,
            race_start_time: timestamp::now_seconds() + (race_duration_hours * 3600),
            is_active: true,
            winner_address: @0x0,
        };
        move_to(organizer, race);
    }

    /// Function for racers to join competition and claim prizes
    public fun join_race_and_claim_prize(
        racer: &signer, 
        race_organizer: address, 
        is_winner: bool
    ) acquires RaceCompetition {
        let racer_addr = signer::address_of(racer);
        let race = borrow_global_mut<RaceCompetition>(race_organizer);
        
        // Check if race is still accepting participants
        assert!(race.is_active && race.current_participants < race.max_participants, 1);
        
        // Collect entry fee from racer
        let entry_payment = coin::withdraw<AptosCoin>(racer, race.entry_fee);
        coin::deposit<AptosCoin>(race_organizer, entry_payment);
        
        // Update race statistics
        race.total_prize_pool = race.total_prize_pool + race.entry_fee;
        race.current_participants = race.current_participants + 1;
        
        // If this racer wins, distribute the prize
        if (is_winner) {
            race.winner_address = racer_addr;
            race.is_active = false;
            // Winner gets 80% of prize pool, organizer keeps 20%
            let winner_prize = (race.total_prize_pool * 80) / 100;
            
        };
    }
}