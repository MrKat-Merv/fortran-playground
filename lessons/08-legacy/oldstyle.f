C     Lesson 08 - Reading FORTRAN 77 (and older) code
C
C     Build & run (from lessons/):   make run L=08
C
C     FIXED FORM rules (files ending in .f or .for):
C       column 1      'C' or '*' means the whole line is a comment
C       columns 1-5   statement label (a number)
C       column 6      any character here = continuation of previous line
C       columns 7-72  the actual code
C       columns 73-80 IGNORED (were card sequence numbers!)
C     Spaces are not significant: "GO TO", "GOTO" and "G O T O" are equal.
C
C     Note: no IMPLICIT NONE. Names starting I-N are INTEGER, others REAL.
C
      PROGRAM OLDSTY
      COMMON /STATS/ TOTAL, NCALL
      DIMENSION X(10)
C
C     Fill the array with a labelled DO loop ending at CONTINUE.
      DO 10 I = 1, 10
         X(I) = FLOAT(I) * 0.5
   10 CONTINUE
C
      TOTAL = 0.0
      NCALL = 0
      CALL ACCUM(X, 10)
      CALL ACCUM(X, 5)
      WRITE (*, 100) TOTAL, NCALL
  100 FORMAT (' TOTAL =', F8.2, '   CALLS =', I3)
C
C     GOTO-based loop: find the first X greater than 3.
      I = 1
   20 IF (X(I) .GT. 3.0) GO TO 30
      I = I + 1
      IF (I .LE. 10) GO TO 20
      WRITE (*, *) 'NONE FOUND'
      GO TO 40
   30 WRITE (*, 110) I, X(I)
  110 FORMAT (' FIRST X > 3 IS X(', I2, ') =', F5.2)
   40 CONTINUE
C
C     COMPUTED GO TO: jump to the K-th label in the list.
      K = 2
      GO TO (51, 52, 53), K
   51 WRITE (*, *) 'BRANCH ONE'
      GO TO 60
   52 WRITE (*, *) 'BRANCH TWO'
      GO TO 60
   53 WRITE (*, *) 'BRANCH THREE'
   60 CONTINUE
C
C     A very long statement uses a continuation character in column 6.
      Y = X(1) + X(2) + X(3) + X(4) + X(5) + X(6) + X(7) + X(8)
     &    + X(9) + X(10)
      WRITE (*, *) 'SUM VIA CONTINUATION LINE:', Y
      END
C
C     -----------------------------------------------------------------
C     An EXTERNAL subroutine. The caller and callee are compiled
C     separately and NOTHING checks that the arguments match. Pass a
C     REAL where an INTEGER is expected and you get garbage, silently.
C     The shared data travels through the COMMON block: both sides must
C     declare it identically, by position, not by name.
C     -----------------------------------------------------------------
      SUBROUTINE ACCUM(A, N)
      COMMON /STATS/ TOTAL, NCALL
      DIMENSION A(N)
      DO 10 I = 1, N
         TOTAL = TOTAL + A(I)
   10 CONTINUE
      NCALL = NCALL + 1
      RETURN
      END
C
C     EXERCISES
C     1. Rewrite this program in modern free-form Fortran in a new file
C        modern.f90: implicit none, a module instead of COMMON, DO/END DO,
C        EXIT instead of GO TO, SELECT CASE instead of computed GO TO.
C     2. In SUBROUTINE ACCUM, change the COMMON line to
C              COMMON /STATS/ NCALL, TOTAL
C        (swapped order). It still compiles. Run it. Explain the output.
C     3. Change "CALL ACCUM(X, 10)" to "CALL ACCUM(X, 10.0)". Does
C        gfortran catch it? (It may warn, because it sees both units in
C        one file - split them into two files and it can't.)
C
C     THE FAMOUS BUG (folklore, often tied to NASA's Mercury project):
C           DO 10 I = 1.10
C     has a dot instead of a comma. Since spaces don't matter and
C     typing is implicit, this is legal: it ASSIGNS 1.10 to a new
C     real variable named DO10I. No loop at all, no error.
