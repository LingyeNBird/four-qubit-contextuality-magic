import FourQubitMagic.FourQubitW52Orbit0

namespace FourQubitMagic

namespace FourQubitCD

set_option maxRecDepth 20000 in
set_option maxHeartbeats 8000000 in
lemma checkOrb0Hits_part2 :
    (((orb0_canonK5.drop 45).take 45).all fun (m, spId, us) => orb0_checkHitsSp42 m spId us) = true := by rfl

end FourQubitCD

end FourQubitMagic
