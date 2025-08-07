module shaistha_addr::RacingGame {
    use aptos_framework::signer;
    use aptos_framework::coin;
    use aptos_framework::aptos_coin::AptosCoin;
    use aptos_framework::timestamp;

    
    struct RaceCompetition has store, key {
        entry_fee: u64,         
        total_prize_pool: u64,   
        max_participants: u64,   
        current_participants: u64, 
        race_start_time: u64,    
        is_active: bool,        
        winner_address: address,
    }

   
    struct RacerRegistration has store, key {
        race_owner: address,    
        entry_paid: u64,         
        registration_time: u64,  
        is_registered: bool,     
    }

    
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


    public fun join_race_and_claim_prize(
        racer: &signer, 
        race_organizer: address, 
        is_winner: bool
    ) acquires RaceCompetition {
        let racer_addr = signer::address_of(racer);
        let race = borrow_global_mut<RaceCompetition>(race_organizer);
        
       
        assert!(race.is_active && race.current_participants < race.max_participants, 1);
        
        
        let entry_payment = coin::withdraw<AptosCoin>(racer, race.entry_fee);
        coin::deposit<AptosCoin>(race_organizer, entry_payment);
        
        
        race.total_prize_pool = race.total_prize_pool + race.entry_fee;
        race.current_participants = race.current_participants + 1;
        

        if (is_winner) {
            race.winner_address = racer_addr;
            race.is_active = false;
          
            let winner_prize = (race.total_prize_pool * 80) / 100;
            
        };
    }

}
