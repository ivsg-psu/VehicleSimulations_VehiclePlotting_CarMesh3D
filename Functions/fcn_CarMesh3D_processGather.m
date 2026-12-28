function [facts, seconds] = fcn_CarMesh3D_processGather(folder, options)
% fcn_CarMesh3D_processGather
% Gathers the FACTS about one vehicle folder that the process state is
% worked out from: which files are there, the fingerprint of what each
% holds, the records kept beside them, the saved answers, what the
% vehicle's script does, how the folder differs from the library's copy,
% and (at depth 'full') what the meshes, the two gate checks and the
% review's checks say. It returns facts only: no state word, no
% judgement, nothing "passed" or "stale". Those belong to
% fcn_CarMesh3D_processDecide, which is given these facts and reads no
% file.
%
% This is the ONLY part of layer 3 ("the process state") of the process
% design that reads files
% (Documents/Documentation_CarMesh3D_processStructure.md, sections 6.1 and
% 11.9), and it reads them only through the functions of layer 1 (the
% fcn_CarMesh3D_record... functions) and layer 2 (fcn_CarMesh3D_meshForm
% and the fcn_CarMesh3D_mesh... functions that are given a mesh). It opens
% no window, reads no preference, writes nothing, keeps nothing in memory
% between calls, and uses no file time: the same folders give the same
% facts on every call. It never reads the journal (constraint AC5): for
% the journal it knows only "is there" and "can be read", from
% fcn_CarMesh3D_recordFiles.
%
% A FACT THAT IS NOT KNOWN IS NEVER GIVEN AS "NO", "NONE" OR ZERO. Every
% fact that may be unknown has a twin that says whether it was worked out
% (a field whose name ends in Known, or Ran for a gate; a count is NaN
% and a record is [] when not known), and facts.NotKnown has one row for
% every such twin that is false, with the reason. Read a fact only with
% its twin. A file that is THERE AND CANNOT BE READ makes its facts "not
% known" (ruling RL38): each count and record has its own reader's
% Exists and Readable beside it.
%
% THE KIND OF FOLDER (ruling RL33). A library folder taken for a working
% copy is the one mistake that opens the library to writes, so the kind
% is told from EVIDENCE, and evidence that conflicts gives 'other', which
% allows nothing downstream. First the three folders (folder,
% LibraryFolder, WorkingFolder) are made canonical: a relative path is
% taken from MATLAB's current folder, then
% java.io.File(...).getCanonicalPath() resolves '.', '..', mixed slashes
% and short names, and gives the letter case the disk has; two paths are
% then the same folder when their texts are equal (ignoring case on
% Windows). (This Java call is the one place this function asks the disk
% anything outside layer 1: it reads names only, and no layer-1 function
% gives a canonical path.) The vehicle's ID is the canonical folder's
% name. The evidence:
%   for 'working':
%     W1 the folder holds a start record, workingCopyStart_<ID>.mat (a
%        FILE fact: only a working copy has one; a record that is there
%        and cannot be read counts too);
%     W2 the caller says so: WorkingFolder is this folder;
%     W3 the caller says so: LibraryFolder is given and is another folder;
%     W4 a NAME: the folder's parent is named Working;
%   for 'library':
%     L1 the caller says so: LibraryFolder is this folder;
%     L2 the caller says so: WorkingFolder is given and is another folder;
%     L3 a NAME: the folder's parent or its parent's parent is named Data
%        or DataSomeday (whole names, ignoring case on Windows).
%   Evidence for one kind only: that kind. For both: 'other', and KindFrom
%   names the evidence that conflicted (a start record in a folder the
%   caller calls the library; a folder under Data that the caller treats
%   as a working copy; ...). None: 'other'. LibraryFolder and
%   WorkingFolder given as the SAME folder is the caller's error
%   (CarMesh3D:badInput). A folder whose name has the form
%   <ID>_setAside_<time> is 'setAside' before any of this.
%   A KIND TOLD BY A NAME ALONE (W4, L3) IS A GUESS: a copied or renamed
%   folder gets the wrong kind. W2, W3, L1 and L2 are only as good as the
%   caller. KindFrom lists the evidence used, so a reader can see which.
%
% FUNCTIONS THAT ARE NOT ON THE LAYER LIST, called at depth 'full', each
% given data already read through layers 1 and 2:
%   fcn_CarMesh3D_applyFaceFlips (given the stage-1 mesh and the flips: it
%       reads no file then), for the saved flips that match no face;
%   fcn_CarMesh3D_lampFunctions (given the folder and the labeled mesh: it
%       reads the lamp-functions file, of which it is the one reader, and
%       writes nothing without FlagSave), for the lamp units;
%   the two gates' assessment functions, in their check mode
%       (fcn_CarMesh3D_assess_lampsAndGlass,
%       fcn_CarMesh3D_assess_faceDirections), each given a mesh in place
%       of a folder, so that they read no file themselves;
%   fcn_CarMesh3D_reviewChecks, for the list of the review's checks,
%       called with TurnedOff given as an empty cell array. Read on
%       2026-12-27: with TurnedOff left out it reads the preference
%       CarMesh3D/ReviewChecksOff; given {} it skips that (its test is
%       "empty and not a cell"), and then only asks each assessment to
%       describe itself, which reads no file and no preference.
%
% THE FACE-DIRECTION CHECK'S MEMO IS EMPTIED AT EVERY FULL GATHER (ruling
% RL35, work item W034). fcn_CarMesh3D_assess_faceDirections keeps, for
% the MATLAB session, the slow part of its check (which way each face
% points) under a key made of the mesh's Vertices and Faces only, while
% that result also reads the glass labels. So with the memo, the same
% folder could give two answers, depending on what was checked before.
% That file is frozen until plan step P5; here its memo is emptied
% (clear, of that one function) just before the check. THE COST: the
% check takes its full time, about 10 to 15 seconds, at EVERY full
% gather, not only the first. Gate(2).Note says so in the facts.
%
% GATE 2'S FINGERPRINT IS OF THREE THINGS (rulings RL87 and RL89, which
% carry out decision D027: gate 2's answer rests on the flips AND the
% covers; the tables' Gates(2).RestsOn, rows TR02 and TR07).
% Gate(2).Fingerprint is ONE fingerprint, made by fcn_CarMesh3D_fingerprint
% from, in this order:
%   1. the fingerprint the assessment gives
%      (fcn_CarMesh3D_assess_faceDirections: which corners each face of
%      the stage-1 mesh has, with the saved flips applied),
%   2. the covers' fingerprint, LabelFingerprints.Covers, and
%   3. the flips file's own fingerprint, Fingerprints.Flips, as
%      fcn_CarMesh3D_recordFingerprints gives it (of the flips' Points,
%      Normals and NumFaces; '' when there is no flips file).
% So a change of the flips OR of the covers gives another fingerprint, and
% an answer saved with the old one no longer matches. Why the third (RL89):
% the faces alone do not show every change of the flips. The stage-1 cache
% of the last build already holds the flips of then, and applying flips
% only turns a face towards its saved direction, never back: a flip TAKEN
% AWAY turns no face of that cache, the assessment's fingerprint stays,
% and gate 2 would stay passed until a build made the cache again and
% moved it there. It is the fingerprint fcn_CarMesh3D_actionAnswerGate
% saves an answer with, and the one fcn_CarMesh3D_processDecide compares
% with Gate(2).AnswerFingerprint.
% When the covers' fingerprint is not known (LabelFingerprintsKnown is
% false), or the flips file is there and could not be fingerprinted (it is
% in FingerprintsUnreadable), while the check ran, Gate(2).Fingerprint is
% '' and NotKnown has the row 'Gate(2).Fingerprint': a part of a
% fingerprint is never given. Pass and CheckText are still the check's.
% WHAT THIS COSTS, said plainly:
%   - ANY save of the flips that changes the flips file's fingerprint
%     makes a gate 2 answer out of date, also one that only puts the same
%     flips in another order and so turns the same faces. A save of the
%     SAME flips does not: layer 1 writes no file then, and who saved and
%     when are not in the fingerprint.
%   - The assessment function is not changed (today's windows use it), so
%     the two no longer agree. A gate 2 answer saved by today's windows
%     carries the assessment's fingerprint alone: in the new process it
%     reads as out of date and must be asked again. A gate 2 answer saved
%     by the action carries the fingerprint of all three: today's windows
%     read it as out of date.
% Gate 1's fingerprint is the assessment's,
% as before. The review's questions (Review.QuestionFingerprints) are not
% touched: 'faceDirections' is not one of them, and no row of the answers
% file is used both as gate 2's answer and as a review answer.
%
% THE STAGE-1 CACHE MADE FROM OTHER INPUTS IS A FACT, NOT A STOP
% (provisional: the lead's default A for open question Q180, until Sean
% answers). fcn_CarMesh3D_meshForm uses a stage-1 cache also when its
% record (checks\stage1RestedOn_<ID>.mat) says it was made from other
% flips, raw mesh, script or parameters than the folder holds now, and
% says so. That is carried here in facts.Stage1Cache: FlagInputsDiffer and
% InputsThatDiffer. It is NOT part of the state: classify and decide do
% not read it, gates 1 and 2 are judged on that stage-1 mesh as it is, and
% fcn_CarMesh3D_processReport prints one notice line for the person.
%
% THE TWO DEPTHS (the design file's section 6.7, ruling RL16):
%   'quick' (default) loads no mesh. It gives the files, the fingerprints,
%       the records, the script's facts, the counts of the edits and
%       flips, the saved answers, the library and working-copy facts, the
%       comparison with the library, and the Flags. Everything that needs
%       a mesh is left at its empty value with its twin false: the two
%       gates' checks, the label fingerprints, the flips that match no
%       face, the lamp units and counts, the review's checks, and what
%       fcn_CarMesh3D_meshForm says of the meshes (Files.MeshForms and
%       Stage1Cache). It serves a view of the
%       files only: decide and classify refuse facts of depth 'quick'.
%   'full' also loads the meshes and runs the checks (about 15 seconds on
%       a 20,000-face vehicle: see the memo above).
%   Both depths give the same value for every fact that 'quick' gives.
%
% WHICH FORM OF THE MESH EACH FACT IS WORKED OUT ON (depth 'full'), AND
% WHEN A CHECK HAS NOT RUN (ruling RL36: a check that cannot be given the
% mesh it is about has NOT run; its Ran is false and Problem says why):
%   Gate 1 ("Are lamps and glass labeled?"): 'labeled' (design file,
%       section 5.2). Not run when that form fell back (it was not made
%       from the stage-1 cache, or something was left out), or when the
%       label edits are there and cannot be read.
%   Gate 2 ("Do all faces point out?"): 'stage1' with the saved flips
%       applied. Not run when the stage-1 form fell back (the built mesh
%       stood in), or when the flips are there and cannot be read. (This
%       departs from today, where the built mesh stands in.)
%   The labels' two fingerprints, and the lamp units: 'labeled', under
%       gate 1's conditions.
%   The lamp counts (Lamps.NumLampFaces, NumWithoutKind): 'built', because
%       that is the mesh today's rule counts on: the main window's
%       fcn_INTERNAL_lampKinds loads the built mesh's file as it is
%       (ruling RL12). So a lamp named since the last build is not
%       counted until the mesh is built again, as today.
%   The review's checks: 'display' (ruling RL32: on the Fit the saved
%       answers' fingerprints are those of that form, and of no other).
%       A STOPGAP (ruling RL37): with no record of a build, the 'display'
%       form is always the built mesh, while today's window would compare
%       the newly labeled mesh once edits were saved after the build. So
%       Review.FlagAnswersMatchKnown is FALSE when the 'display' form
%       fell back, or when there is no (readable) build record and a
%       label-edits file exists. It becomes known again once the build
%       record is written with every working copy (decision D020, plan
%       step P4). Files.MeshForms.Display carries what the form was made
%       from (Base, FlagFallback, Reason, BuildRecord).
%
% THE RAW MESH (rulings CG28, RL39): a vehicle's raw mesh may be kept
% outside its folder by design (the built-in sample; a model over 5 MB
% kept in the model folder). Nobody can yet say from the folder whether
% the raw mesh SHOULD be in it. So: facts.Files.Exists.RawMesh is what
% fcn_CarMesh3D_recordFiles gives for the vehicle's own folder;
% facts.RawMeshExpectedKnown is FALSE whenever the raw mesh is not in the
% folder (true when it is: then nothing is in question); and
% facts.RawMeshNote stays '' (kept for the day a layer-1 function can
% say where a script keeps its raw mesh). FOR CLASSIFY: raise "raw mesh
% missing" only when RawMeshExpectedKnown is true, which today means
% never.
%
% A SAVE MADE WHILE THE FACTS ARE GATHERED could mix two states of the
% folder. The six watched files are fingerprinted at the start and again
% at the end: facts.FlagSteady is true when the two are equal. When it is
% false, gather again. (It sees only the watched files; a caller that
% must be sure of every file gathers twice and compares.)
%
% SPEED, WITH NO MEMO: one full gather fingerprints the watched files
% many times and loads the stage-1 cache several times, because each
% lower function reads what it needs itself. Values already loaded are
% passed on where a lower function takes them (the labeled mesh to
% fcn_CarMesh3D_lampFunctions; every mesh to the functions given a
% mesh). The others would need a new input, which is not this function's
% to add: fcn_CarMesh3D_meshForm (the fingerprints, the stage-1 mesh, the
% edits and flips already read), fcn_CarMesh3D_recordLabelEdits,
% fcn_CarMesh3D_recordFaceFlips and fcn_CarMesh3D_recordScript (the
% fingerprints), fcn_CarMesh3D_recordFolderCompare (both folders'
% fingerprints).
%
% WHERE THIS DIFFERS FROM THE CONTRACT'S FIRST TABLE OF FACTS (section
% 11.9), by the rulings written after it:
%   - Exists and Readable are inside facts.Files, with Checked and
%     MeshForms (rulings CG2 and CG29).
%   - FlagBuiltByFallback is NOT a fact: no file-time fallback is built
%     anywhere (decision D020). With no record of a build, BuildRecord is
%     [].
%   - UnknownGates is NOT a fact (ruling RL15): classify works it out
%     from AnswerKeys and the tables.
%   - The input FlagFresh is not built: nothing is kept between calls
%     (decision D019). The input WorkingFolder is new (ruling RL19).
%   - FaceFlips.LabelsFingerprint is named CoversFingerprint.
%   - STILL NOT GATHERED: the review's check on realism, which reads
%     another vehicle's mesh (ruling RL32): it is named in
%     Review.NotKnownChecks.
%
% FORMAT:
%
%       [facts, seconds] = fcn_CarMesh3D_processGather(folder, (LibraryFolder=libraryFolder), (WorkingFolder=workingFolder), (Depth=depth), (FigNum=figNum))
%
% INPUTS:
%
%      folder: a vehicle's folder: its own, a working copy or a demo copy.
%      The folder's name is the vehicle's ID. Any spelling of the path is
%      taken (relative, '.', '..', either slash): it is made canonical
%      first. The folder must exist (error CarMesh3D:noFolder, in fast
%      mode too), with one exception: a folder whose NAME has the form
%      <ID>_setAside_<time> is a set-aside copy (ruling CG17): its Kind,
%      ID and time are read from the name, no file inside is looked at,
%      and it is not even asked whether the folder is there.
%
%     (OPTIONAL INPUTS, given as Name=Value pairs)
%
%      LibraryFolder: the folder of the library's copy of this vehicle
%      (its name must be the same ID; it must exist). Give it when folder
%      is the working copy. Given as the folder itself, it says "this IS
%      the library's copy", and then there is no OTHER copy to compare
%      with: every comparison is "not known" (ruling RL34). '' (default):
%      the library is not looked at. This function never finds the
%      library by itself.
%
%      WorkingFolder: the folder where this vehicle's working copy is, or
%      would be (its name must be the same ID; it need not exist: whether
%      it does is the fact asked for). Give it when folder is the
%      library's copy. Given as the folder itself, it says "this IS the
%      working copy". '' (default): whether a working copy exists is "not
%      known".
%
%      LibraryFolder and WorkingFolder given as the same folder, or
%      either with another name than the vehicle's ID, is an error
%      (CarMesh3D:badInput), in every mode.
%
%      Depth: 'quick' (default) or 'full' (see above).
%
%      FigNum: not used (no plot); -1 for fast mode (the text inputs are
%      not checked for their class; the folders and the depth are checked
%      in every mode).
%
% OUTPUTS:
%
%      facts: one structure. EVERY field is always there, with the empty
%      value given here when the fact is not known or its file is
%      missing. The fields, in order (T/F: one true or false; text: a
%      char row, '' when empty; names: a 1 x N cell array of text, 1 x 0
%      when empty):
%
%        Kind: 'library', 'working', 'setAside' or 'other' (see above).
%        KindFrom: text: the evidence the kind was told from, or the
%            evidence that conflicted.
%        ID: text: the vehicle's ID (for a set-aside copy, without the
%            ending).
%        Folder: text: the folder, as a full path.
%        SetAsideTime: text: the time in a set-aside folder's name.
%        Depth: 'quick' or 'full': the depth this call was made at.
%        FlagSteady: T/F: the watched files' fingerprints were the same
%            at the end of the gathering as at its start (see above).
%            False for a set-aside folder (nothing was read).
%        Files: a structure:
%            Exists, Readable: each a structure of T/F, and
%            Checked: a structure of words (how deep the test behind
%                Readable looks), all three as fcn_CarMesh3D_recordFiles
%                gives them, with the fields Script, Parameters, RawMesh,
%                LabelEdits, FaceFlips, LampFunctions, LampSources, Mesh,
%                Levels, Outline, Journal, Answers, BuildRecord, Stage1.
%                Empty: all false, and '' for each word.
%            MeshForms: a structure with the fields Raw, Stage1, Built,
%                Labeled and Display, each a structure of what
%                fcn_CarMesh3D_meshForm said when asked for that form:
%                FlagAsked (false at depth 'quick'), FlagMesh (a mesh
%                came back), Base ('raw', 'stage1', 'built' or ''),
%                FlagFallback (T/F), Reason (text), and BuildRecord
%                (text: for 'display', what the record of the last build
%                said: 'labelsSame', 'labelsChanged' or 'none'; '' for
%                the other forms). This is the real test of a mesh: a
%                mesh file can be Readable above and give no mesh here.
%        Stage1Cache: was the stage-1 cache made from what the folder
%            holds now? (provisional, Q180; see above). A structure:
%            FlagKnown: T/F: fcn_CarMesh3D_meshForm was asked for the
%                'stage1' form and answered (false at depth 'quick')
%            FlagInputsDiffer: T/F: the cache was used, its record
%                (checks\stage1RestedOn_<ID>.mat) can be read, and an
%                input of it is not as the record has it. False with no
%                cache, with no record, and when all four match.
%            InputsThatDiffer: names: which of Flips, RawMesh, Script and
%                Parameters differ; 1 x 0 when FlagInputsDiffer is false
%            Not part of the state: classify and decide do not read it.
%        Fingerprints: as fcn_CarMesh3D_recordFingerprints returns:
%            Labels, Flips, Script, Parameters, RawMesh, Mesh (text; ''
%            for a file that is missing OR could not be read).
%        FingerprintsUnreadable: names: the watched files that are there
%            and could not be read (their fingerprint is '', which then
%            does not mean "missing").
%        FlagFingerprintsKnown: T/F: every watched file that is there was
%            read.
%        BuildRecord: the record of the last build, as
%            fcn_CarMesh3D_recordBuildInputs returns it; [] when there is
%            none or it cannot be read.
%        BuildRecordExists: T/F: the record's file is there.
%        FlagBuildRecordKnown: T/F: false when the file is there and gave
%            no record (it cannot be read): then [] is not "no record".
%        ScriptReplaysFlips: T/F: a build by this script replays the
%            saved flips: its code calls fcn_CarMesh3D_applyFaceFlips AND
%            it is known not to build from a body style (a body-style
%            script holds the call in a branch it never runs).
%        ScriptFromBodyStyle: T/F: the script builds the vehicle from a
%            body style.
%        FlagScriptFactsKnown: T/F: both were read from the script. When
%            false, the two above are false and mean nothing.
%        Script: the raw facts from fcn_CarMesh3D_recordScript: FlagRead,
%            FlagHoldsFlipCall (its code holds the call, reached or not),
%            FlagFromBodyStyle, FlagFromBodyStyleKnown (T/F), Fingerprint
%            (text).
%        RawMeshNote: text: '' (see above).
%        RawMeshExpectedKnown: T/F: false whenever the raw mesh is not in
%            the folder (see above).
%        LabelEdits: Exists, Readable (T/F: the edits file, as its reader
%            fcn_CarMesh3D_recordLabelEdits takes it); FlagKnown: T/F:
%            false when the file is there and cannot be read; NumEdits,
%            NumEmptyFilter: numbers (0 with no file; NaN when not
%            known).
%        LabelFingerprintsKnown: T/F: true only when the labeled mesh was
%            made from the stage-1 cache with nothing left out (ruling
%            CG26) and the label edits could be read.
%        LabelFingerprints: Covers, Names (text, from
%            fcn_CarMesh3D_meshLabelFingerprints on the labeled mesh);
%            both '' when not known.
%        FaceFlips: Exists, Readable (T/F: the flips file, as its reader
%            fcn_CarMesh3D_recordFaceFlips takes it); FlagNumSavedKnown:
%            T/F: false when the file is there and cannot be read;
%            NumSaved: number (0 with no file; NaN when not known);
%            NumMissing: number: the saved flips that match no face of
%            the stage-1 mesh (NaN when not worked out);
%            CoversFingerprint: text: the covers fingerprint the flips
%            were saved against, from the record RestedOn.Flips ('' when
%            there is none); FlagRecordIsCurrent: T/F: true ONLY when
%            there is such a record, it holds a Flips fingerprint, and
%            that is the flips file's fingerprint now (ruling CG30: a
%            record with no Flips fingerprint in it is NOT current);
%            FlagRecordIsCurrentKnown: T/F: false when the record is
%            there and cannot be read, or the flips file could not be
%            fingerprinted.
%        RestedOn: the two records of fcn_CarMesh3D_recordRestedOn:
%            Flips, Start: the record, or [] (none, or not readable);
%            FlipsExists, FlipsReadable, StartExists, StartReadable: T/F,
%            from that reader; FlagFlipsKnown, FlagStartKnown: T/F: false
%            when the file is there and cannot be read (a damaged record
%            is "not known", not "no record").
%        Answers: Exists, Readable (T/F: the answers file, as its reader
%            fcn_CarMesh3D_recordAnswers takes it); FlagKnown: T/F: false
%            when the file is there and cannot be read, or its table has
%            no Key, Answer and Fingerprint columns. The twin of
%            Gate.Answer (and what is saved with it), AnswerKeys,
%            Review.FlagApproved and Review.FlagRestedOnMatches.
%        Gate: a 1 x 2 structure, for gate 1 and gate 2:
%            Key: 'lampsAndGlass', 'faceDirections'
%            Ran: T/F: the automatic check ran on the mesh it is about
%            Pass (T/F), CheckText, Fingerprint (text): what it gave
%                (false, '', '' when it did not run). For gate 2 the
%                Fingerprint is of the check's fingerprint, the covers'
%                AND the flips file's (rulings RL87, RL89; see above): ''
%                also when the check ran and the covers' or the flips'
%                fingerprint is not known, with the row
%                'Gate(2).Fingerprint' in NotKnown
%            Answer: the saved answer ('', 'Yes', 'No'), with
%            AnswerFingerprint, Who, When (text) as saved with it. The
%                answer is given as saved, whatever its fingerprint:
%                whether it still holds is for decide. Read with
%                Answers.FlagKnown.
%            FlagSkipped: T/F: the check was not run because of the depth
%            Problem: text: why the check did not run though it was asked
%                for (no mesh, a mesh that fell back, edits or flips that
%                cannot be read, or the check's own error)
%            Note: text: for gate 2, that its memo is emptied before the
%                check and what that costs (ruling RL35); '' for gate 1
%        Lamps:
%            FlagCountsKnown: T/F: the built mesh was counted
%            NumLampFaces, NumWithoutKind: numbers: the faces with a lamp
%                kind, and the light faces with none, on the built mesh
%                (from fcn_CarMesh3D_meshLampCounts; NaN when not known)
%            FlagEveryLampHasKind: T/F: NumLampFaces is above 0 and
%                NumWithoutKind is 0; false when not known
%            CountsMeshForm: 'built' when the counts were worked out; ''
%            FlagUnitsKnown: T/F: the lamp-functions file was read
%                against a labeled mesh that did not fall back
%            UnitsFromLabels: names: the lamp units the labels give
%            UnitsInFile: names: the units the file names
%        Review:
%            FlagApproved: T/F: the decision is Approve (read with
%                Answers.FlagKnown)
%            NumReviewAnswered: number: the answered rows of the answers
%                file whose check is one of the review's (the two gates'
%                own answers are not counted); NaN when not worked out
%            FlagAnswersMatch: T/F: the saved review answers have the
%                fingerprints their checks give now on the 'display'
%                mesh, as fcn_CarMesh3D_meshReviewFingerprints judges it
%            FlagAnswersMatchKnown: T/F: only then is FlagAnswersMatch
%                an answer. False also by the stopgap above (RL37).
%            NotKnownChecks: names: the review's questions whose
%                fingerprint could not be worked out (today 'realism')
%            MeshForm: 'display' when the review's checks were run; ''
%            FlagSkipped: T/F: they were not run because of the depth
%            FlagRestedOnMatches: T/F: the answers the decision rested on
%                are the answers now: the same keys with the same answers
%                and fingerprints, counting only rows that hold an answer
%            FlagRestedOnKnown: T/F: the file holds a decision with the
%                answers it rested on
%            QuestionFingerprints: a 1 x N structure array, one entry per
%                question of the review (the list of
%                fcn_CarMesh3D_reviewChecks, in its order: today the
%                seven keys of the tables' ReviewKeys), saying which
%                fingerprint an answer to that question would rest on
%                NOW (ruling RL78). An action that saves a review answer
%                compares the fingerprint its caller hands in with this
%                one, and refuses an answer whose fingerprint differs or
%                whose question is not known here. Fields of each entry:
%                    Assessment: the check's key
%                    Key: the question's key (today the same), as in the
%                        answers file's column Key
%                    FlagKnown: T/F: the fingerprint was worked out, on
%                        the 'display' mesh, and that mesh is no stand-in
%                    Fingerprint: text, 1 x 64: the fingerprint now; ''
%                        when FlagKnown is false
%                    Reason: text: why it is not known; '' when it is
%                1 x 0 (NO entry) when the review's checks were not run:
%                depth 'quick', no 'display' mesh, an answers file that
%                cannot be read, or an error of the checks. A QUESTION
%                WITH NO ENTRY IS NOT KNOWN. Every entry is not known
%                when the 'display' mesh fell back or by the stopgap
%                above (RL37); 'realism' is not known today (it reads
%                another vehicle's mesh). Nothing of classify or decide
%                reads this field, and it has no row in NotKnown: each
%                entry carries its own FlagKnown and Reason.
%        AnswerKeys: names: the keys of the answers file that hold an
%            answer, sorted (read with Answers.FlagKnown).
%        Commit:
%            FlagChangedFilesKnown: T/F: this folder is a working copy
%                (Kind 'working'), LibraryFolder was given as another
%                folder, and the two were compared
%                (fcn_CarMesh3D_recordFolderCompare)
%            ChangedFiles: names: the files that hold something else than
%                the library's, and the files only this folder has (1 x 0
%                when not known, which is NOT "none")
%            OnlyInLibrary: names: the files only the library has (a file
%                removed from the working copy)
%            Unreadable: names: the files in both folders that could not
%                be opened in one of them (they are in ChangedFiles)
%            FlagLibraryChangedKnown, FlagLibraryChanged: T/F: the
%                opposite of Flags.libraryUnchanged, with the same twin
%        Library:
%            FlagGiven: T/F: LibraryFolder was given AND is another
%                folder, so there is a library copy to compare with
%            FlagSameAsFolder: T/F: LibraryFolder was given as this
%                folder itself (then FlagGiven is false: ruling RL34)
%            Folder: text: the library folder, canonical ('' when not
%                FlagGiven)
%            Fingerprints: the library copy's six, as
%                fcn_CarMesh3D_recordFingerprints returns them
%            FingerprintsUnreadable: names: its watched files that are
%                there and could not be read
%            DiffersFromFolder: for each watched file, T/F: the library's
%                fingerprint is not this folder's now (all false when not
%                FlagGiven: read it with FlagGiven)
%            FlagKnown: T/F: FlagGiven AND this folder holds a readable
%                start record, so that the per-file comparison below was
%                made
%            ComparedWithStart: for each watched file, T/F: the start
%                record names it and it was compared
%            ChangedSinceStart: for each watched file, T/F: the library's
%                fingerprint now is not the one in the start record. A
%                DETAIL FOR THE REPORT ONLY: it covers six files, and is
%                never the basis of Flags.libraryUnchanged. False for a
%                file that was not compared: read it with
%                ComparedWithStart.
%            NotInStart: names: the watched files the start record does
%                not name
%            FolderFingerprintAtStart: text: the start record's
%                Fingerprints.Folder: the one fingerprint of every file a
%                commit carries, of the library when the copy was made
%                ('' when the record has none)
%            FolderFingerprint: text: that fingerprint of the library
%                now, from fcn_CarMesh3D_recordFolderFingerprint ('' when
%                not worked out or not complete). It is worked out only
%                when the start record holds one to compare with.
%            FlagFolderFingerprintKnown: T/F: both are there and the one
%                of now is complete
%        WorkingCopy: FlagGiven: T/F: WorkingFolder was given; Folder:
%            text: it, canonical; FlagExists: T/F: the folder is there;
%            FlagParentExists: T/F: it is not there and its parent folder
%            is; FlagKnown: T/F: one of the two could be said. (How it is
%            asked, through layer 1 only: fcn_CarMesh3D_recordFiles is
%            called on the folder, and then on its parent, and its error
%            CarMesh3D:noFolder is taken as "is not there". A parent that
%            is a drive's root cannot be asked this way: not known.)
%        Flags: the plain true/false facts the transitions table reads
%            (ruling RL19), each with a twin of the same name ending in
%            Known. A flag whose twin is false is false and means
%            nothing:
%            inLibrary: Kind is 'library'
%            isWorkingCopy: Kind is 'working'
%            noWorkingCopy: Kind is 'library', WorkingFolder was given,
%                no folder is there, and its parent folder is there.
%                Known when WorkingCopy.FlagKnown, or when Kind is
%                'working' (then false).
%            workingCopyWithChanges: Kind is 'working' and
%                Commit.ChangedFiles or Commit.OnlyInLibrary is not
%                empty. Known when Commit.FlagChangedFilesKnown, or when
%                Kind is not 'working' (then false).
%            meshExists: the built mesh's file is there AND
%                Files.Readable says it can be read
%            noMesh: the built mesh's file is not there. (A mesh file
%                that is there and cannot be read is neither.)
%            libraryUnchanged (rulings RL24 and RL34): true ONLY when
%                this folder holds a readable start record with a
%                Fingerprints.Folder, LibraryFolder was given as another
%                folder, and the library's folder fingerprint now is
%                complete and EQUAL to it; false when it is complete and
%                different; NOT KNOWN in every other case, a start record
%                with only the six watched fingerprints included.
%            importInputsExist (ruling RL53): the vehicle's script and
%                its parameters file are both there and both readable
%                (Files.Exists and Files.Readable for Script and
%                Parameters). Known whenever the folder's files were
%                looked at (always, but for a set-aside folder).
%            For a set-aside folder inLibrary and isWorkingCopy are
%            known (both false); the other six are not known. For Kind
%            'other', isWorkingCopy, inLibrary and
%            workingCopyWithChanges are known false, so nothing that
%            writes is opened.
%        NotKnown: an N x 2 cell array of text: one row for every twin
%            above that says "not worked out", with the twin's name as in
%            this list (such as 'Lamps.FlagUnitsKnown', 'Gate(1).Ran',
%            'LabelEdits.FlagKnown', 'Flags.libraryUnchangedKnown';
%            'FaceFlips.NumMissing' and 'Review.NumReviewAnswered' for
%            the two counts that are NaN with no twin; 'FlagSteady' when
%            it is false; 'Files.MeshForms' at depth 'quick';
%            'Gate(2).Fingerprint' when gate 2's check ran and its
%            fingerprint could not be made, RL87) and why.
%
%      seconds: a structure with the time spent on each group of facts:
%      Files, Fingerprints, Records, Library, Commit, MeshForms,
%      LabelFingerprints, Gate1, Gate2, Lamps, Review and Total (0 for a
%      group that was skipped).
%
% DEPENDENCIES:
%
%      fcn_CarMesh3D_recordFiles, fcn_CarMesh3D_recordFingerprints,
%      fcn_CarMesh3D_recordBuildInputs, fcn_CarMesh3D_recordLabelEdits,
%      fcn_CarMesh3D_recordFaceFlips, fcn_CarMesh3D_recordAnswers,
%      fcn_CarMesh3D_recordRestedOn, fcn_CarMesh3D_recordScript,
%      fcn_CarMesh3D_recordFolderCompare,
%      fcn_CarMesh3D_recordFolderFingerprint, fcn_CarMesh3D_meshForm,
%      fcn_CarMesh3D_meshLabelFingerprints, fcn_CarMesh3D_meshLampCounts,
%      fcn_CarMesh3D_meshReviewFingerprints, fcn_CarMesh3D_reviewChecks,
%      fcn_CarMesh3D_applyFaceFlips, fcn_CarMesh3D_lampFunctions,
%      fcn_CarMesh3D_assess_lampsAndGlass,
%      fcn_CarMesh3D_assess_faceDirections, fcn_CarMesh3D_fingerprint
%
% EXAMPLES:
%
%       facts = fcn_CarMesh3D_processGather(demoFiles.Folder);
%       [facts, seconds] = fcn_CarMesh3D_processGather(workFolder, LibraryFolder=vehicleFolder, Depth='full');
%
%       See the script: script_test_fcn_CarMesh3D_processGather.m
%       for a full test suite.
%
% This function was written on 2026_12_27 by S. Brennan (drafted with
% Claude)
% Questions or comments? sbrennan@psu.edu

% REVISION HISTORY:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processGather
%   % * First write (drafted with Claude): layer 3 of the process design,
%   %   % the contract of its section 11.9 with the rulings CG2, CG17,
%   %   % CG18, CG26 to CG30 and decisions D018 to D027
%   % * Second pass (drafted with Claude), rulings RL11 to RL19, RL24,
%   %   % RL27, RL32: the script's facts, the lamp counts, the review's
%   %   % checks and the comparison with the library, each from its new
%   %   % layer-1 or layer-2 function; the input WorkingFolder and the
%   %   % facts WorkingCopy and Flags; UnknownGates removed; NotKnown has
%   %   % one row per twin that is false
%   % * Third pass, after review (drafted with Claude), rulings RL33 to
%   %   % RL39: canonical paths, and the kind told from evidence, with
%   %   % 'other' when it conflicts; "library unchanged" only from the
%   %   % fingerprint of every file a commit carries; the face-direction
%   %   % check's memo emptied before the check; a gate check on a
%   %   % stand-in mesh has not run; the review's match not known by the
%   %   % stopgap; each count and record with its reader's Exists and
%   %   % Readable, and unreadable is "not known"; RawMeshExpectedKnown;
%   %   % FlagSteady
%   % * Fourth pass (drafted with Claude), ruling RL53: the flag
%   %   % importInputsExist, with its twin
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processGather
%   % * Ruling RL78 (drafted with Claude): the new fact
%   %   % Review.QuestionFingerprints, the fingerprint an answer to each
%   %   % review question would rest on now, or "not known" with the
%   %   % reason. Nothing that classify or decide reads is changed
%   % * Ruling RL87, for decision D027 (drafted with Claude): gate 2's
%   %   % fingerprint is one fingerprint of the assessment's fingerprint
%   %   % and the covers' fingerprint, so a cover change makes a gate 2
%   %   % answer out of date (row TR02); not known when the covers are
%   %   % not. The assessment function is not changed, so a gate 2 answer
%   %   % saved by today's windows must be asked again here, and one saved
%   %   % by the action reads out of date in today's windows
%   % * Ruling RL89 (drafted with Claude): the flips file's own
%   %   % fingerprint is the third part of gate 2's fingerprint. A flip
%   %   % taken away turns no face of a stage-1 cache that already holds
%   %   % it, so the faces alone left gate 2 passed (against row TR07).
%   %   % The cost: a save that only reorders the same flips also makes a
%   %   % gate 2 answer out of date
%   % * The new fact Stage1Cache (drafted with Claude; provisional, the
%   %   % lead's default A for open question Q180): whether the stage-1
%   %   % cache was made from other inputs than the folder holds now, and
%   %   % which, as fcn_CarMesh3D_meshForm reports it. Not part of the
%   %   % state

% TO-DO:
%
% 2026_12_27 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processGather
%   % * The review's check on realism reads another vehicle's mesh: not
%   %   % gathered until it is ruled how (RL32)
%   % * Where a vehicle's raw mesh is expected (CG28, RL39)
%   % * The clear of fcn_CarMesh3D_assess_faceDirections goes when that
%   %   % function's memo is keyed by all it reads (W034, plan step P5)
% 2026_12_28 by Sean Brennan, sbrennan@psu.edu
% - In fcn_CarMesh3D_processGather
%   % * Gate 2's fingerprint is made here, apart from the assessment's
%   %   % (RL87): one home for it once today's windows are switched over
%   %   % (plan step P5)
%   % * Stage1Cache is provisional until Sean answers open question Q180

arguments
    folder
    options.LibraryFolder = ''   % The library's copy of this vehicle; '' for none
    options.WorkingFolder = ''   % Where this vehicle's working copy is or would be; '' for none
    options.Depth = 'quick'      % 'quick' (no mesh is loaded) or 'full'
    options.FigNum = []          % Not used; -1 for fast mode
end

%% Debugging and Input checks

% Check if flag_max_speed set. This occurs if the FigNum option is given
% a value of -1, which is not a valid figure number.
flag_max_speed = 0; % The default. This runs code with all error checking
if isequal(options.FigNum,-1)
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 0; % Flag to perform input checking
    flag_max_speed = 1;
else
    % Check to see if we are externally setting debug mode to be "on"
    flag_do_debug = 0; % Flag to print on entry and exit, for debugging
    flag_check_inputs = 1; % Flag to perform input checking
    MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS = getenv("MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS");
    MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG = getenv("MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG");
    if ~isempty(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS) && ~isempty(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG)
        flag_do_debug = str2double(MATLABFLAG_CARMESH3D_FLAG_DO_DEBUG);
        flag_check_inputs  = str2double(MATLABFLAG_CARMESH3D_FLAG_CHECK_INPUTS);
    end
end

if flag_do_debug % If debugging is on, print on entry/exit to the function
    st = dbstack; %#ok<*UNRCH>
    fprintf(1,'STARTING function: %s, in file: %s\n',st(1).name,st(1).file);
end

%% check input arguments?

% EDIT HERE: the names of the depths
depthNames = {'quick', 'full'};
% End of EDIT HERE

if 0==flag_max_speed
    if flag_check_inputs
        % Check the text inputs
        for name = {'LibraryFolder', 'WorkingFolder'}
            value = options.(name{1});
            if ~(ischar(value) || (isstring(value) && isscalar(value)))
                error('CarMesh3D:badInput', '%s must be text: a folder, or '''' for none.', name{1});
            end
        end
        if ~(ischar(options.Depth) || (isstring(options.Depth) && isscalar(options.Depth)))
            error('CarMesh3D:badInput', 'Depth must be text: one of %s.', strjoin(depthNames, ', '));
        end
    end
end
% (checked in fast mode too: a depth that is not known has no facts to
% give, and a folder with no name has no vehicle)
depth = char(options.Depth);
if ~any(strcmp(depth, depthNames))
    error('CarMesh3D:badInput', 'Depth must be one of: %s. It was: %s', strjoin(depthNames, ', '), depth);
end
% (the three folders, canonical BEFORE any comparison: ruling RL33)
[folder, folderName] = fcn_INTERNAL_canonicalFolder(folder);
libraryFolder = '';
libraryName = '';
if ~isempty(char(options.LibraryFolder))
    [libraryFolder, libraryName] = fcn_INTERNAL_canonicalFolder(options.LibraryFolder);
end
workingFolder = '';
workingName = '';
if ~isempty(char(options.WorkingFolder))
    [workingFolder, workingName] = fcn_INTERNAL_canonicalFolder(options.WorkingFolder);
end
% (one folder cannot be both the library's copy and the working copy)
if ~isempty(libraryFolder) && ~isempty(workingFolder) && fcn_INTERNAL_sameFolder(libraryFolder, workingFolder)
    error('CarMesh3D:badInput', 'LibraryFolder and WorkingFolder are the same folder (%s): one folder cannot be both.', libraryFolder);
end

%% Main code starts here

totalTimer = tic;
seconds = struct('Files', 0, 'Fingerprints', 0, 'Records', 0, 'Library', 0, 'Commit', 0, 'MeshForms', 0, ...
    'LabelFingerprints', 0, 'Gate1', 0, 'Gate2', 0, 'Lamps', 0, 'Review', 0, 'Total', 0);
facts = fcn_INTERNAL_emptyFacts(folderName, folder, depth);
watchedNames = fieldnames(facts.Fingerprints)';

% A set-aside copy? Its name says so (ruling CG17): nothing inside is
% looked at, and every other fact stays at its empty value.
setAsideParts = regexp(folderName, '^(.+?)_setAside_(.+)$', 'tokens', 'once');
flagSetAside = ~isempty(setAsideParts);

if flagSetAside
    facts.Kind = 'setAside';
    facts.KindFrom = 'the folder''s name has the form <ID>_setAside_<time>';
    facts.ID = setAsideParts{1};
    facts.SetAsideTime = setAsideParts{2};
    sweepReason = 'a set-aside folder: no file inside it is looked at (ruling CG17)';
    % (a set-aside folder is neither the library's copy nor a working copy)
    facts.Flags.inLibraryKnown = true;
    facts.Flags.isWorkingCopyKnown = true;
else
    vehicleID = folderName;
    sweepReason = 'not worked out in this call';

    % (the other copies must be the same vehicle: layer 1 takes the ID
    % from the folder's name, and would find no file under another name)
    if ~isempty(libraryFolder) && ~fcn_INTERNAL_sameName(libraryName, vehicleID)
        error('CarMesh3D:badInput', ['LibraryFolder must be the library''s copy of the same vehicle: its name is "%s", ' ...
            'and this folder''s is "%s".'], libraryName, vehicleID);
    end
    if ~isempty(workingFolder) && ~fcn_INTERNAL_sameName(workingName, vehicleID)
        error('CarMesh3D:badInput', ['WorkingFolder must be the working copy of the same vehicle: its name is "%s", ' ...
            'and this folder''s is "%s".'], workingName, vehicleID);
    end
    flagCallerSaysLibrary = ~isempty(libraryFolder) && fcn_INTERNAL_sameFolder(libraryFolder, folder);
    flagLibraryOther = ~isempty(libraryFolder) && ~flagCallerSaysLibrary;
    flagCallerSaysWorking = ~isempty(workingFolder) && fcn_INTERNAL_sameFolder(workingFolder, folder);
    flagWorkingOther = ~isempty(workingFolder) && ~flagCallerSaysWorking;

    %% The files: which are there, and which can be read as their kind
    % (this call also checks that the folder exists: error
    % CarMesh3D:noFolder)
    groupTimer = tic;
    [files, filesInfo] = fcn_CarMesh3D_recordFiles(folder, FigNum=-1);
    facts.Folder = filesInfo.Folder;
    facts.Files.Exists = files.Exists;
    facts.Files.Readable = files.Readable;
    facts.Files.Checked = files.Checked;
    % (whether the raw mesh should be in the folder cannot be said yet:
    % rulings CG28 and RL39)
    facts.RawMeshExpectedKnown = files.Exists.RawMesh;
    if ~facts.RawMeshExpectedKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'RawMeshExpectedKnown', ...
            'the raw mesh is not in the folder, and no layer-1 function can yet say whether this vehicle keeps it there (CG28, RL39)');
    end
    seconds.Files = toc(groupTimer);

    %% The fingerprints of what the watched files hold
    groupTimer = tic;
    [facts.Fingerprints, fingerprintInfo] = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    fingerprintsAtStart = facts.Fingerprints;
    facts.FingerprintsUnreadable = reshape(cellstr(fingerprintInfo.Unreadable), 1, []);
    facts.FlagFingerprintsKnown = isempty(facts.FingerprintsUnreadable);
    if ~facts.FlagFingerprintsKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FlagFingerprintsKnown', ...
            sprintf('a watched file is there and could not be read (its fingerprint is ''''): %s', strjoin(facts.FingerprintsUnreadable, ', ')));
    end
    seconds.Fingerprints = toc(groupTimer);

    %% The records, the script, the edits, the flips and the answers
    % (each with its own reader's Exists and Readable; a file that is
    % there and cannot be read is "not known": ruling RL38)
    groupTimer = tic;
    facts.BuildRecord = fcn_CarMesh3D_recordBuildInputs(folder, FigNum=-1);
    facts.BuildRecordExists = files.Exists.BuildRecord;
    facts.FlagBuildRecordKnown = ~(facts.BuildRecordExists && isempty(facts.BuildRecord));
    if ~facts.FlagBuildRecordKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FlagBuildRecordKnown', 'the build record''s file is there and cannot be read as a record');
    end

    % (what the script does, read from its code by layer 1; none of its
    % text comes here. Ruling RL11.)
    scriptFacts = fcn_CarMesh3D_recordScript(folder, FigNum=-1);
    facts.Script.FlagRead = logical(scriptFacts.FlagReplaysFlipsKnown);
    facts.Script.FlagHoldsFlipCall = logical(scriptFacts.FlagReplaysFlips);
    facts.Script.FlagFromBodyStyle = logical(scriptFacts.FlagFromBodyStyle);
    facts.Script.FlagFromBodyStyleKnown = logical(scriptFacts.FlagFromBodyStyleKnown);
    facts.Script.Fingerprint = char(scriptFacts.Fingerprint);
    facts.FlagScriptFactsKnown = facts.Script.FlagRead && facts.Script.FlagFromBodyStyleKnown;
    if facts.FlagScriptFactsKnown
        % (a body-style script holds the call in a branch it never runs:
        % flips are replayed only by a script with a model of its own)
        facts.ScriptFromBodyStyle = facts.Script.FlagFromBodyStyle;
        facts.ScriptReplaysFlips = facts.Script.FlagHoldsFlipCall && ~facts.Script.FlagFromBodyStyle;
    elseif ~facts.Script.FlagRead
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FlagScriptFactsKnown', 'the vehicle''s script is missing or could not be read');
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FlagScriptFactsKnown', ...
            'the script was read, but its own rule for building from a body style could not be read from its code (see fcn_CarMesh3D_recordScript)');
    end

    % (the label edits)
    [~, editsInfo] = fcn_CarMesh3D_recordLabelEdits(folder, FigNum=-1);
    facts.LabelEdits.Exists = logical(editsInfo.Exists);
    facts.LabelEdits.Readable = logical(editsInfo.Readable);
    facts.LabelEdits.FlagKnown = ~(editsInfo.Exists && ~editsInfo.Readable);
    if facts.LabelEdits.FlagKnown
        facts.LabelEdits.NumEdits = editsInfo.NumEdits;
        facts.LabelEdits.NumEmptyFilter = editsInfo.NumEmptyFilter;
    else
        facts.LabelEdits.NumEdits = NaN;
        facts.LabelEdits.NumEmptyFilter = NaN;
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'LabelEdits.FlagKnown', 'the label edits file is there and cannot be read');
    end
    flagEditsUnreadable = ~facts.LabelEdits.FlagKnown;

    % (the face flips)
    [faceFlips, flipsInfo] = fcn_CarMesh3D_recordFaceFlips(folder, FigNum=-1);
    facts.FaceFlips.Exists = logical(flipsInfo.Exists);
    facts.FaceFlips.Readable = logical(flipsInfo.Readable);
    facts.FaceFlips.FlagNumSavedKnown = ~(flipsInfo.Exists && ~flipsInfo.Readable);
    if facts.FaceFlips.FlagNumSavedKnown
        facts.FaceFlips.NumSaved = flipsInfo.NumSaved;
    else
        facts.FaceFlips.NumSaved = NaN;
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FaceFlips.FlagNumSavedKnown', 'the face flips file is there and cannot be read');
    end
    flagFlipsUnreadable = ~facts.FaceFlips.FlagNumSavedKnown;

    % (what the flips were saved against, and what this working copy
    % started from: rulings CG18 and CG30, decision D023)
    [facts.RestedOn.Flips, restedInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'flips', FigNum=-1);
    facts.RestedOn.FlipsExists = logical(restedInfo.Exists);
    facts.RestedOn.FlipsReadable = logical(restedInfo.Readable);
    facts.RestedOn.FlagFlipsKnown = ~(restedInfo.Exists && ~restedInfo.Readable);
    if ~facts.RestedOn.FlagFlipsKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'RestedOn.FlagFlipsKnown', ...
            'the record of what the flips were saved against is there and cannot be read (a damaged record is not "no record")');
    end
    [facts.RestedOn.Start, restedInfo] = fcn_CarMesh3D_recordRestedOn(folder, 'start', FigNum=-1);
    facts.RestedOn.StartExists = logical(restedInfo.Exists);
    facts.RestedOn.StartReadable = logical(restedInfo.Readable);
    facts.RestedOn.FlagStartKnown = ~(restedInfo.Exists && ~restedInfo.Readable);
    if ~facts.RestedOn.FlagStartKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'RestedOn.FlagStartKnown', ...
            'the start record is there and cannot be read (a damaged record is not "no record")');
    end
    % (is the flips' record the record of the flips as they are now?
    % Only a record that holds the flips' own fingerprint can say: CG30)
    if ~facts.RestedOn.FlagFlipsKnown
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FaceFlips.FlagRecordIsCurrentKnown', 'the record of what the flips were saved against cannot be read');
    elseif any(strcmp(facts.FingerprintsUnreadable, 'Flips'))
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FaceFlips.FlagRecordIsCurrentKnown', 'the face flips file could not be fingerprinted');
    else
        facts.FaceFlips.FlagRecordIsCurrentKnown = true;
        if isstruct(facts.RestedOn.Flips)
            restedOnFlips = facts.RestedOn.Flips.Fingerprints;
            facts.FaceFlips.FlagRecordIsCurrent = isfield(restedOnFlips, 'Flips') && ~isempty(restedOnFlips.Flips) ...
                && strcmp(restedOnFlips.Flips, facts.Fingerprints.Flips);
        end
    end
    if isstruct(facts.RestedOn.Flips) && isfield(facts.RestedOn.Flips.Fingerprints, 'Covers')
        facts.FaceFlips.CoversFingerprint = facts.RestedOn.Flips.Fingerprints.Covers;
    end

    % (the saved answers: each gate's, as saved, and the review's decision)
    [answers, summary, answersInfo] = fcn_CarMesh3D_recordAnswers(folder, FigNum=-1);
    facts.Answers.Exists = logical(answersInfo.Exists);
    facts.Answers.Readable = logical(answersInfo.Readable);
    flagAnswerColumns = istable(answers) && all(ismember({'Key', 'Answer', 'Fingerprint'}, answers.Properties.VariableNames));
    facts.Answers.FlagKnown = ~(answersInfo.Exists && ~answersInfo.Readable) && flagAnswerColumns;
    if facts.Answers.FlagKnown
        facts.Review.FlagApproved = logical(answersInfo.FlagApproved);
        answerKeys = string(answers.Key);
        flagAnswered = strlength(string(answers.Answer)) > 0;
        facts.AnswerKeys = reshape(cellstr(unique(answerKeys(flagAnswered))), 1, []);
        for ith_gate = 1:numel(facts.Gate)
            % (the first row of that key that holds an answer, as the
            % main window takes it today)
            row = find(answerKeys == string(facts.Gate(ith_gate).Key) & flagAnswered, 1);
            if ~isempty(row)
                facts.Gate(ith_gate).Answer = char(string(answers.Answer(row)));
                facts.Gate(ith_gate).AnswerFingerprint = char(string(answers.Fingerprint(row)));
                facts.Gate(ith_gate).Who = fcn_INTERNAL_cellText(answers, 'Who', row);
                facts.Gate(ith_gate).When = fcn_INTERNAL_cellText(answers, 'When', row);
            end
        end
        [facts.Review.FlagRestedOnMatches, facts.Review.FlagRestedOnKnown] = fcn_INTERNAL_restedOnMatches(answers, summary);
        if ~facts.Review.FlagRestedOnKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Review.FlagRestedOnKnown', ...
                'the answers file holds no decision with the answers it rested on');
        end
    else
        answersWhyNot = 'the answers file is there and cannot be read, or its table has no Key, Answer and Fingerprint columns';
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Answers.FlagKnown', answersWhyNot);
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Review.FlagRestedOnKnown', answersWhyNot);
    end
    seconds.Records = toc(groupTimer);

    %% The library's copy, when the caller says where it is
    % (given as this folder itself, there is no other copy to compare
    % with: every comparison stays "not known". Ruling RL34.)
    groupTimer = tic;
    facts.Library.FlagSameAsFolder = flagCallerSaysLibrary;
    if flagLibraryOther
        facts.Library.FlagGiven = true;
        % (this call also checks that the library's folder exists)
        [libraryNow, libraryInfo] = fcn_CarMesh3D_recordFingerprints(libraryFolder, FigNum=-1);
        facts.Library.Folder = libraryFolder;
        facts.Library.Fingerprints = libraryNow;
        facts.Library.FingerprintsUnreadable = reshape(cellstr(libraryInfo.Unreadable), 1, []);
        for ith_name = 1:numel(watchedNames)
            name = watchedNames{ith_name};
            facts.Library.DiffersFromFolder.(name) = ~strcmp(libraryNow.(name), facts.Fingerprints.(name));
        end
        if isstruct(facts.RestedOn.Start)
            startFingerprints = facts.RestedOn.Start.Fingerprints;
            % (file by file, for the six watched files: a detail for the
            % report, decisions D023 and D024; never the basis of the
            % flag "library unchanged")
            facts.Library.FlagKnown = true;
            for ith_name = 1:numel(watchedNames)
                name = watchedNames{ith_name};
                if isfield(startFingerprints, name)
                    facts.Library.ComparedWithStart.(name) = true;
                    facts.Library.ChangedSinceStart.(name) = ~strcmp(libraryNow.(name), startFingerprints.(name));
                else
                    facts.Library.NotInStart{1, end+1} = name;
                end
            end
            % (the whole of what a commit carries, as one fingerprint:
            % the start record's against the library's now. Ruling RL34.)
            if isfield(startFingerprints, 'Folder') && ~isempty(startFingerprints.Folder)
                facts.Library.FolderFingerprintAtStart = startFingerprints.Folder;
                [folderFingerprint, folderInfo] = fcn_CarMesh3D_recordFolderFingerprint(libraryFolder, FigNum=-1);
                if folderInfo.FlagComplete && ~isempty(folderFingerprint.Fingerprint)
                    facts.Library.FolderFingerprint = char(folderFingerprint.Fingerprint);
                    facts.Library.FlagFolderFingerprintKnown = true;
                    libraryWhyNot = '';
                else
                    libraryWhyNot = sprintf('the library''s folder fingerprint is not complete: a file of it could not be read (%s)', ...
                        strjoin(reshape(cellstr(folderInfo.Unreadable), 1, []), ', '));
                end
            else
                libraryWhyNot = ['the start record does not cover every file a commit carries: it holds no fingerprint of the whole ' ...
                    'library folder (Fingerprints.Folder), only those of single files'];
            end
        elseif ~facts.RestedOn.FlagStartKnown
            libraryWhyNot = 'the start record is there and cannot be read, so what the library held when the copy was made is not known';
        else
            libraryWhyNot = 'this folder holds no start record (workingCopyStart_<ID>.mat), so what the library held when the copy was made is not known';
        end
        if ~facts.Library.FlagKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Library.FlagKnown', libraryWhyNot);
        end
    elseif flagCallerSaysLibrary
        libraryWhyNot = 'LibraryFolder was given as this folder itself, so there is no other copy to compare with (ruling RL34)';
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Library.FlagKnown', libraryWhyNot);
    else
        libraryWhyNot = 'LibraryFolder was not given, and this function does not look for the library by itself';
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Library.FlagKnown', libraryWhyNot);
    end
    if facts.Library.FlagFolderFingerprintKnown
        facts.Commit.FlagLibraryChangedKnown = true;
        facts.Commit.FlagLibraryChanged = ~strcmp(facts.Library.FolderFingerprint, facts.Library.FolderFingerprintAtStart);
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Library.FlagFolderFingerprintKnown', libraryWhyNot);
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Commit.FlagLibraryChangedKnown', libraryWhyNot);
    end

    %% The working copy's folder, when the caller says where it would be
    % (whether a folder is there, asked through layer 1 only: it is asked
    % to read the folder, and its error "no folder" is the answer no; any
    % other error is an error. "No working copy" needs the folder's
    % parent to be there, asked the same way.)
    if ~isempty(workingFolder)
        facts.WorkingCopy.FlagGiven = true;
        facts.WorkingCopy.Folder = workingFolder;
        facts.WorkingCopy.FlagExists = flagCallerSaysWorking || fcn_INTERNAL_folderIsThere(workingFolder);
        if ~facts.WorkingCopy.FlagExists
            facts.WorkingCopy.FlagParentExists = fcn_INTERNAL_folderIsThere(fileparts(workingFolder));
        end
        facts.WorkingCopy.FlagKnown = facts.WorkingCopy.FlagExists || facts.WorkingCopy.FlagParentExists;
        if ~facts.WorkingCopy.FlagKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'WorkingCopy.FlagKnown', ...
                'neither the working folder nor its parent folder could be found (a missing or unreachable place is not "no working copy")');
        end
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'WorkingCopy.FlagKnown', ...
            'WorkingFolder was not given, and this function does not look for the working copy by itself');
    end
    seconds.Library = toc(groupTimer);

    %% Which kind of folder: from the evidence (ruling RL33; see the header)
    pathParts = regexp(folder, '[\\/]+', 'split');
    parentName = '';
    grandparentName = '';
    if numel(pathParts) >= 2
        parentName = pathParts{end-1};
    end
    if numel(pathParts) >= 3
        grandparentName = pathParts{end-2};
    end
    % EDIT HERE: the evidence for each kind (a short word for each, and
    % whether it holds)
    workingEvidence = { ...
        'the folder holds a start record (workingCopyStart_<ID>.mat)',        facts.RestedOn.StartExists; ...
        'the caller gave this folder as WorkingFolder',                        flagCallerSaysWorking; ...
        'the caller gave another folder as LibraryFolder',                     flagLibraryOther; ...
        'the folder''s parent is named Working (a name: a guess)',             fcn_INTERNAL_sameName(parentName, 'Working')};
    libraryEvidence = { ...
        'the caller gave this folder as LibraryFolder',                        flagCallerSaysLibrary; ...
        'the caller gave another folder as WorkingFolder',                     flagWorkingOther; ...
        'the folder is under a folder named Data or DataSomeday (a name: a guess)', ...
            any(cellfun(@(above) fcn_INTERNAL_sameName(above, 'Data') || fcn_INTERNAL_sameName(above, 'DataSomeday'), {parentName, grandparentName}))};
    % End of EDIT HERE
    workingSays = workingEvidence([workingEvidence{:, 2}], 1)';
    librarySays = libraryEvidence([libraryEvidence{:, 2}], 1)';
    if ~isempty(workingSays) && ~isempty(librarySays)
        facts.Kind = 'other';
        facts.KindFrom = sprintf('the evidence conflicts. For a working copy: %s. For the library''s copy: %s.', ...
            strjoin(workingSays, '; '), strjoin(librarySays, '; '));
    elseif ~isempty(workingSays)
        facts.Kind = 'working';
        facts.KindFrom = strjoin(workingSays, '; ');
    elseif ~isempty(librarySays)
        facts.Kind = 'library';
        facts.KindFrom = strjoin(librarySays, '; ');
    else
        facts.Kind = 'other';
        facts.KindFrom = 'no evidence for a working copy or for the library''s copy';
    end

    %% What a commit would carry: this working copy against the library's copy
    groupTimer = tic;
    if strcmp(facts.Kind, 'working') && flagLibraryOther
        [comparison, comparisonInfo] = fcn_CarMesh3D_recordFolderCompare(folder, libraryFolder, FigNum=-1);
        facts.Commit.ChangedFiles = [reshape(comparison.Changed, 1, []), reshape(comparison.OnlyInFolder, 1, [])];
        facts.Commit.OnlyInLibrary = reshape(comparison.OnlyInLibrary, 1, []);
        facts.Commit.Unreadable = reshape(cellstr(comparisonInfo.Unreadable), 1, []);
        facts.Commit.FlagChangedFilesKnown = true;
    elseif ~strcmp(facts.Kind, 'working')
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Commit.FlagChangedFilesKnown', ...
            sprintf('this folder is not a working copy (its kind is ''%s''), so it is not compared with the library', facts.Kind));
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Commit.FlagChangedFilesKnown', ...
            'LibraryFolder was not given as another folder, so there is no library copy to compare with');
    end
    seconds.Commit = toc(groupTimer);

    %% What needs a mesh: only at depth 'full'
    if strcmp(depth, 'quick')
        quickReason = 'depth ''quick'' loads no mesh';
        facts.Gate(1).FlagSkipped = true;
        facts.Gate(2).FlagSkipped = true;
        facts.Review.FlagSkipped = true;
        for name = {'Files.MeshForms', 'Stage1Cache.FlagKnown', 'LabelFingerprintsKnown', 'FaceFlips.NumMissing', 'Gate(1).Ran', 'Gate(2).Ran', ...
                'Lamps.FlagCountsKnown', 'Lamps.FlagUnitsKnown', 'Review.NumReviewAnswered', 'Review.FlagAnswersMatchKnown'}
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, name{1}, quickReason);
        end
    else
        %% The named forms of the mesh (layer 2), and what each was made from
        groupTimer = tic;
        % (the field of MeshForms, and the form asked for)
        formNames = {'Raw', 'raw'; 'Stage1', 'stage1'; 'Built', 'built'; 'Labeled', 'labeled'; 'Display', 'display'};
        meshes = struct('Raw', [], 'Stage1', [], 'Built', [], 'Labeled', [], 'Display', []);
        for ith_form = 1:size(formNames, 1)
            formField = formNames{ith_form, 1};
            asked = facts.Files.MeshForms.(formField);
            asked.FlagAsked = true;
            try
                [meshes.(formField), formSource] = fcn_CarMesh3D_meshForm(folder, formNames{ith_form, 2}, FigNum=-1);
                asked.FlagMesh = ~isempty(meshes.(formField));
                asked.Base = formSource.Base;
                asked.FlagFallback = logical(formSource.FlagFallback);
                asked.Reason = formSource.Reason;
                asked.BuildRecord = char(formSource.BuildRecord);
                if strcmp(formField, 'Stage1')
                    % (was the stage-1 cache made from what the folder
                    % holds now? Carried as layer 2 reports it; not part
                    % of the state. Provisional, Q180.)
                    facts.Stage1Cache.FlagKnown = true;
                    facts.Stage1Cache.FlagInputsDiffer = logical(formSource.FlagStage1Stale);
                    facts.Stage1Cache.InputsThatDiffer = reshape(cellstr(formSource.Stage1StaleInputs), 1, []);
                end
            catch formError
                % (the two errors fcn_CarMesh3D_meshForm still stops
                % with: here they are a fact, not a stop)
                meshes.(formField) = [];
                asked.Reason = sprintf('fcn_CarMesh3D_meshForm stopped with an error: %s', formError.message);
            end
            facts.Files.MeshForms.(formField) = asked;
        end
        stage1Mesh = meshes.Stage1;
        builtMesh = meshes.Built;
        labeledMesh = meshes.Labeled;
        displayMesh = meshes.Display;
        clear meshes
        if ~facts.Stage1Cache.FlagKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Stage1Cache.FlagKnown', strtrim(['the stage-1 form could not be asked for. ' ...
                facts.Files.MeshForms.Stage1.Reason]));
        end
        seconds.MeshForms = toc(groupTimer);

        % Is each mesh the one its facts are about? A mesh that fell back
        % is a stand-in, and a check given a stand-in has not run (ruling
        % RL36). '' when it is; else why not.
        labeledForm = facts.Files.MeshForms.Labeled;
        stage1Form = facts.Files.MeshForms.Stage1;
        labeledWhyNot = '';
        if ~labeledForm.FlagMesh
            labeledWhyNot = strtrim(['There is no labeled mesh. ' labeledForm.Reason]);
        elseif ~strcmp(labeledForm.Base, 'stage1') || labeledForm.FlagFallback
            labeledWhyNot = strtrim(['The labeled mesh was not made from the stage-1 cache with nothing left out: it is a stand-in. ' labeledForm.Reason]);
        elseif flagEditsUnreadable
            labeledWhyNot = 'The label edits file is there and cannot be read, so the labeled mesh does not hold the saved edits.';
        end
        stage1WhyNot = '';
        if ~stage1Form.FlagMesh
            stage1WhyNot = strtrim(['There is no stage-1 mesh. ' stage1Form.Reason]);
        elseif ~strcmp(stage1Form.Base, 'stage1') || stage1Form.FlagFallback
            stage1WhyNot = strtrim(['The stage-1 mesh is a stand-in (the stage-1 cache is missing or cannot be read). ' stage1Form.Reason]);
        elseif flagFlipsUnreadable
            stage1WhyNot = 'The face flips file is there and cannot be read, so the saved flips cannot be applied.';
        end

        %% The two fingerprints of the labels, by purpose (rule R9)
        % (only from a labeled mesh made from the stage-1 cache with
        % nothing left out: ruling CG26)
        groupTimer = tic;
        if isempty(labeledWhyNot)
            try
                labelFingerprints = fcn_CarMesh3D_meshLabelFingerprints(labeledMesh, FigNum=-1);
                facts.LabelFingerprints.Covers = labelFingerprints.Covers;
                facts.LabelFingerprints.Names = labelFingerprints.Names;
                facts.LabelFingerprintsKnown = true;
            catch labelError
                facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'LabelFingerprintsKnown', ...
                    sprintf('fcn_CarMesh3D_meshLabelFingerprints stopped with an error: %s', labelError.message));
            end
        else
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'LabelFingerprintsKnown', labeledWhyNot);
        end
        seconds.LabelFingerprints = toc(groupTimer);

        %% Gate 1: the automatic check, on the labeled mesh
        groupTimer = tic;
        if isempty(labeledWhyNot)
            facts.Gate(1) = fcn_INTERNAL_runCheck(facts.Gate(1), @fcn_CarMesh3D_assess_lampsAndGlass, labeledMesh, vehicleID);
        else
            facts.Gate(1).Problem = labeledWhyNot;
        end
        if ~facts.Gate(1).Ran
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Gate(1).Ran', facts.Gate(1).Problem);
        end
        seconds.Gate1 = toc(groupTimer);

        %% Gate 2: the automatic check, on the stage-1 mesh with the saved flips
        groupTimer = tic;
        facts.Gate(2).Note = ['The face-direction check''s memo is emptied before every check (ruling RL35, work item W034), ' ...
            'so the check takes its full time, about 10 to 15 seconds, at every full gathering.'];
        if isempty(stage1WhyNot)
            flippedMesh = stage1Mesh;
            if flipsInfo.Exists
                try
                    [flippedMesh, turnInfo] = fcn_CarMesh3D_applyFaceFlips(stage1Mesh, faceFlips, 'FigNum', -1);
                    facts.FaceFlips.NumMissing = turnInfo.NumMissing;
                catch turnError
                    flippedMesh = [];
                    facts.Gate(2).Problem = sprintf('The saved flips could not be applied: %s', turnError.message);
                    facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FaceFlips.NumMissing', facts.Gate(2).Problem);
                end
            else
                facts.FaceFlips.NumMissing = 0;   % (no flips file: no flip is missing)
            end
            if isempty(facts.Gate(2).Problem)
                % RL35, W034: fcn_CarMesh3D_assess_faceDirections keeps a
                % memo (a persistent) keyed by the mesh's Vertices and
                % Faces only, while its result also reads the glass
                % labels. Emptied here, for that one function, so that
                % the same folder always gives the same fact. That file
                % is frozen until plan step P5.
                clear fcn_CarMesh3D_assess_faceDirections
                facts.Gate(2) = fcn_INTERNAL_runCheck(facts.Gate(2), @fcn_CarMesh3D_assess_faceDirections, flippedMesh, vehicleID);
                % RL87 and RL89, for D027: gate 2's answer rests on the
                % flips AND the covers, and the assessment's fingerprint
                % is of the faces alone. So the fingerprint given here is
                % one fingerprint of three things, in this order: the
                % assessment's, the covers', and the flips file's own
                % ('' when there is no flips file). The flips file's is
                % needed because the faces alone do not show every change
                % of the flips: on a stage-1 cache that already holds an
                % old flip, taking that flip away turns no face back.
                % With the covers or the flips' fingerprint not known it
                % cannot be made, and a part of it is not given in its
                % place.
                flagFlipsFingerprintKnown = ~any(strcmp(facts.FingerprintsUnreadable, 'Flips'));
                if facts.Gate(2).Ran && facts.LabelFingerprintsKnown && flagFlipsFingerprintKnown
                    facts.Gate(2).Fingerprint = fcn_CarMesh3D_fingerprint(facts.Gate(2).Fingerprint, facts.LabelFingerprints.Covers, facts.Fingerprints.Flips);
                elseif facts.Gate(2).Ran && ~facts.LabelFingerprintsKnown
                    facts.Gate(2).Fingerprint = '';
                    facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Gate(2).Fingerprint', ['gate 2''s check ran, but its fingerprint is of the check, ' ...
                        'of the covers and of the flips (D027, RL87, RL89), and the covers'' fingerprint is not known (LabelFingerprintsKnown)']);
                elseif facts.Gate(2).Ran
                    facts.Gate(2).Fingerprint = '';
                    facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Gate(2).Fingerprint', ['gate 2''s check ran, but its fingerprint is of the check, ' ...
                        'of the covers and of the flips (D027, RL87, RL89), and the flips file is there and could not be fingerprinted']);
                end
            end
        else
            facts.Gate(2).Problem = stage1WhyNot;
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FaceFlips.NumMissing', stage1WhyNot);
        end
        if ~facts.Gate(2).Ran
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Gate(2).Ran', facts.Gate(2).Problem);
        end
        seconds.Gate2 = toc(groupTimer);

        %% The lamps: the counts on the built mesh, and the units
        groupTimer = tic;
        % (the counts, on the mesh today's rule counts on: the built
        % mesh as it is. Ruling RL12.)
        countsWhyNot = 'there is no built mesh to count';
        if ~isempty(builtMesh)
            try
                counts = fcn_CarMesh3D_meshLampCounts(builtMesh, FigNum=-1);
                if counts.FlagLabeled
                    facts.Lamps.FlagCountsKnown = true;
                    facts.Lamps.NumLampFaces = counts.NumLampFaces;
                    facts.Lamps.NumWithoutKind = counts.NumWithoutKind;
                    facts.Lamps.FlagEveryLampHasKind = logical(counts.FlagEveryLampHasKind);
                    facts.Lamps.CountsMeshForm = 'built';
                else
                    countsWhyNot = 'the built mesh has no labels that can be counted';
                end
            catch countsError
                countsWhyNot = sprintf('fcn_CarMesh3D_meshLampCounts stopped with an error: %s', countsError.message);
            end
        end
        if ~facts.Lamps.FlagCountsKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Lamps.FlagCountsKnown', countsWhyNot);
        end
        % (the units: the ones the labels give, and the ones the file
        % names; only on a labeled mesh that is no stand-in)
        unitsWhyNot = labeledWhyNot;
        if isempty(labeledWhyNot) && ~(isfield(labeledMesh, 'LabelFaceLamp') && isfield(labeledMesh, 'LabelLampNames'))
            unitsWhyNot = 'the labeled mesh has no lamp labels';
        elseif isempty(labeledWhyNot)
            % (a unit the file names and the labels no longer give is a
            % fact here, in UnitsInFile: the warning for it is not wanted)
            oldWarning = warning('off', 'CarMesh3D:lampFunctionsDropped');
            restoreWarning = onCleanup(@() warning(oldWarning));
            try
                [~, lampUnits, lampInfo] = fcn_CarMesh3D_lampFunctions(folder, 'Mesh', labeledMesh, 'FigNum', -1);
                unitNames = reshape({lampUnits.Name}, 1, []);
                facts.Lamps.UnitsFromLabels = unitNames;
                if lampInfo.FromFile
                    facts.Lamps.FlagUnitsKnown = true;
                    facts.Lamps.UnitsInFile = [setdiff(unitNames, reshape(cellstr(lampInfo.Added), 1, []), 'stable'), ...
                        reshape(cellstr(lampInfo.Dropped), 1, [])];
                else
                    unitsWhyNot = 'there is no lamp-functions file (UnitsFromLabels is given all the same)';
                end
            catch lampError
                unitsWhyNot = sprintf('fcn_CarMesh3D_lampFunctions stopped with an error: %s', lampError.message);
            end
            clear restoreWarning
        end
        if ~facts.Lamps.FlagUnitsKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Lamps.FlagUnitsKnown', unitsWhyNot);
        end
        seconds.Lamps = toc(groupTimer);

        %% The review's checks: do the saved answers rest on what the mesh is now?
        % (on the 'display' form: ruling RL32. The list of checks is
        % asked for with TurnedOff given, so that no preference is read.)
        groupTimer = tic;
        displayForm = facts.Files.MeshForms.Display;
        reviewWhyNot = '';
        countWhyNot = '';
        if isempty(displayMesh)
            reviewWhyNot = strtrim(['there is no ''display'' mesh to hand the review''s checks. ' displayForm.Reason]);
            countWhyNot = reviewWhyNot;
        elseif ~(facts.Answers.FlagKnown && all(ismember({'Assessment', 'Status'}, answers.Properties.VariableNames)))
            reviewWhyNot = 'the answers file cannot be read, or its table has no Assessment, Key, Status and Fingerprint columns';
            countWhyNot = reviewWhyNot;
        else
            try
                reviewList = fcn_CarMesh3D_reviewChecks('TurnedOff', {}, 'FigNum', -1);
                reviewFacts = fcn_CarMesh3D_meshReviewFingerprints(displayMesh, reviewList, 'Answers', answers, 'FigNum', -1);
                facts.Review.MeshForm = 'display';
                facts.Review.NumReviewAnswered = reviewFacts.NumAnswered;
                facts.Review.NotKnownChecks = reshape(cellstr(reviewFacts.NotKnown(:, 1)), 1, []);
                % (the stopgap of ruling RL37: is the 'display' mesh the
                % mesh today's window would compare?)
                if displayForm.FlagFallback
                    reviewWhyNot = strtrim(['the ''display'' mesh fell back, so it is a stand-in. ' displayForm.Reason]);
                elseif isempty(facts.BuildRecord) && facts.LabelEdits.Exists
                    reviewWhyNot = ['there is no readable record of the last build and a label-edits file exists: the ''display'' mesh is then ' ...
                        'the built mesh, which may not hold the saved edits (a stopgap until the build record is written with every working copy: RL37, D020)'];
                elseif ~reviewFacts.FlagAnswersMatchKnown
                    reviewWhyNot = sprintf(['the saved answers of the review could not all be compared: %d of %d were. ' ...
                        'The checks with no fingerprint: %s'], reviewFacts.NumCompared, reviewFacts.NumAnswered, strjoin(facts.Review.NotKnownChecks, ', '));
                else
                    facts.Review.FlagAnswersMatch = logical(reviewFacts.FlagAnswersMatch);
                    facts.Review.FlagAnswersMatchKnown = true;
                end
                % (ruling RL78: the fingerprint an answer to each question
                % would rest on now. None is given from a stand-in mesh:
                % in the two cases of the stopgap above, reviewWhyNot is
                % the reason the mesh is a stand-in.)
                standInWhyNot = '';
                if displayForm.FlagFallback || (isempty(facts.BuildRecord) && facts.LabelEdits.Exists)
                    standInWhyNot = reviewWhyNot;
                end
                facts.Review.QuestionFingerprints = fcn_INTERNAL_questionFingerprints(reviewFacts.Checks, standInWhyNot);
            catch reviewError
                reviewWhyNot = sprintf('the review''s checks stopped with an error: %s', reviewError.message);
                if isnan(facts.Review.NumReviewAnswered)
                    countWhyNot = reviewWhyNot;
                end
            end
        end
        if ~facts.Review.FlagAnswersMatchKnown
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Review.FlagAnswersMatchKnown', reviewWhyNot);
        end
        if isnan(facts.Review.NumReviewAnswered)
            facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Review.NumReviewAnswered', countWhyNot);
        end
        seconds.Review = toc(groupTimer);
    end

    %% The plain flags the transitions table reads (ruling RL19)
    % (each with its twin ...Known; a flag is set only when it is known)
    facts.Flags.inLibrary = strcmp(facts.Kind, 'library');
    facts.Flags.inLibraryKnown = true;
    facts.Flags.isWorkingCopy = strcmp(facts.Kind, 'working');
    facts.Flags.isWorkingCopyKnown = true;
    facts.Flags.meshExists = facts.Files.Exists.Mesh && facts.Files.Readable.Mesh;
    facts.Flags.meshExistsKnown = true;
    facts.Flags.noMesh = ~facts.Files.Exists.Mesh;
    facts.Flags.noMeshKnown = true;
    % (what an import needs is there: the script and the parameters,
    % each there and readable. Ruling RL53.)
    facts.Flags.importInputsExist = facts.Files.Exists.Script && facts.Files.Readable.Script ...
        && facts.Files.Exists.Parameters && facts.Files.Readable.Parameters;
    facts.Flags.importInputsExistKnown = true;
    % (no working copy: a fact about the library's copy)
    if facts.Flags.isWorkingCopy
        facts.Flags.noWorkingCopyKnown = true;   % (this folder is one: false)
    elseif facts.WorkingCopy.FlagKnown
        facts.Flags.noWorkingCopy = facts.Flags.inLibrary && ~facts.WorkingCopy.FlagExists && facts.WorkingCopy.FlagParentExists;
        facts.Flags.noWorkingCopyKnown = true;
    elseif facts.WorkingCopy.FlagGiven
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Flags.noWorkingCopyKnown', ...
            'neither the working folder nor its parent folder could be found');
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Flags.noWorkingCopyKnown', ...
            'WorkingFolder was not given, so whether a working copy exists was not asked');
    end
    % (a working copy with changes: from the comparison with the library;
    % a file only the library has is a change too: it was removed here)
    if ~facts.Flags.isWorkingCopy
        facts.Flags.workingCopyWithChangesKnown = true;   % (not a working copy: false)
    elseif facts.Commit.FlagChangedFilesKnown
        facts.Flags.workingCopyWithChanges = ~isempty(facts.Commit.ChangedFiles) || ~isempty(facts.Commit.OnlyInLibrary);
        facts.Flags.workingCopyWithChangesKnown = true;
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Flags.workingCopyWithChangesKnown', ...
            'this working copy was not compared with the library (LibraryFolder was not given as another folder)');
    end
    % (the library unchanged since this copy was made: true only when the
    % fingerprint of every file a commit carries was compared and found
    % equal. Rulings RL24 and RL34: never true because nothing, or only a
    % part, was compared.)
    if facts.Commit.FlagLibraryChangedKnown
        facts.Flags.libraryUnchanged = ~facts.Commit.FlagLibraryChanged;
        facts.Flags.libraryUnchangedKnown = true;
    else
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'Flags.libraryUnchangedKnown', libraryWhyNot);
    end

    %% Did a watched file change while the facts were gathered?
    fingerprintsAtEnd = fcn_CarMesh3D_recordFingerprints(folder, FigNum=-1);
    facts.FlagSteady = isequal(fingerprintsAtStart, fingerprintsAtEnd);
    if ~facts.FlagSteady
        facts.NotKnown = fcn_INTERNAL_note(facts.NotKnown, 'FlagSteady', ...
            'a watched file changed while the facts were gathered: they may mix two states of the folder. Gather again.');
    end
end

% Every twin that says "not worked out" has its row in NotKnown: the ones
% with no row yet get the general reason
facts.NotKnown = fcn_INTERNAL_sweep(facts, sweepReason);
seconds.Total = toc(totalTimer);

%% Any debugging?
% (nothing is drawn: FigNum is used only for fast mode)
if flag_do_debug
    fprintf(1,'ENDING function: %s, in file: %s\n\n',st(1).name,st(1).file);
end

end % Ends main function

%% Functions follow
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%   ______                _   _
%  |  ____|              | | (_)
%  | |__ _   _ _ __   ___| |_ _  ___  _ __  ___
%  |  __| | | | '_ \ / __| __| |/ _ \| '_ \/ __|
%  | |  | |_| | | | | (__| |_| | (_) | | | \__ \
%  |_|   \__,_|_| |_|\___|\__|_|\___/|_| |_|___/
%
% See: https://patorjk.com/software/taag/#p=display&f=Big&t=Functions
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%% fcn_INTERNAL_canonicalFolder
function [folder, folderName] = fcn_INTERNAL_canonicalFolder(folder)
% The folder as a canonical full path with no slash at its end, and its
% name (ruling RL33). A relative path is taken from MATLAB's current
% folder (Java would take it from its own). Then Java's canonical path:
% '.', '..', mixed slashes and short names resolved, and the letter case
% the disk has for the parts that exist. Whether the folder is there is
% asked by the layer-1 function that first reads it. An error when the
% folder is not text, is empty, or has no name (a drive's root).
if ~(ischar(folder) || (isstring(folder) && isscalar(folder))) || isempty(strtrim(char(folder)))
    error('CarMesh3D:noFolder', 'folder must be the name of a vehicle''s folder (text).');
end
folder = char(folder);
if isempty(regexp(folder, '^([A-Za-z]:|[\\/])', 'once'))
    % (no drive letter and no slash in front: relative to the current folder)
    folder = fullfile(pwd, folder);
end
folder = regexprep(char(java.io.File(folder).getCanonicalPath()), '[\\/]+$', '');
[~, namePart, extensionPart] = fileparts(folder);
folderName = [namePart extensionPart];
if isempty(folder) || isempty(folderName)
    error('CarMesh3D:noFolder', 'folder must be a vehicle''s folder that exists: "%s" is not one.', folder);
end
end % Ends fcn_INTERNAL_canonicalFolder

%% fcn_INTERNAL_sameFolder
function flagSame = fcn_INTERNAL_sameFolder(folderOne, folderTwo)
% True when two canonical paths are the same folder: the same text,
% ignoring letter case on Windows
if ispc
    flagSame = strcmpi(folderOne, folderTwo);
else
    flagSame = strcmp(folderOne, folderTwo);
end
end % Ends fcn_INTERNAL_sameFolder

%% fcn_INTERNAL_sameName
function flagSame = fcn_INTERNAL_sameName(nameOne, nameTwo)
% True when two folder names are the same whole name, ignoring letter
% case on Windows
if ispc
    flagSame = strcmpi(nameOne, nameTwo);
else
    flagSame = strcmp(nameOne, nameTwo);
end
end % Ends fcn_INTERNAL_sameName

%% fcn_INTERNAL_folderIsThere
function flagThere = fcn_INTERNAL_folderIsThere(folder)
% Whether a folder is there, asked through layer 1 only:
% fcn_CarMesh3D_recordFiles reads it, and its error "no folder" is the
% answer no (also for a place with no name, such as a drive's root,
% which that function cannot be asked about). Any other error is an
% error.
flagThere = false;
if isempty(folder)
    return;
end
try
    fcn_CarMesh3D_recordFiles(folder, FigNum=-1);
    flagThere = true;
catch folderError
    if ~strcmp(folderError.identifier, 'CarMesh3D:noFolder')
        rethrow(folderError);
    end
end
end % Ends fcn_INTERNAL_folderIsThere

%% fcn_INTERNAL_emptyFacts
function facts = fcn_INTERNAL_emptyFacts(vehicleID, folder, depth)
% The facts with every field there, each at its empty value. EDIT HERE to
% add a fact: this is the one list of the fields of facts (the header's
% list describes it, and the test script checks every field's class).
% (the files fcn_CarMesh3D_recordFiles knows, in its order: the test
% script checks this list against that function's)
fileNames = {'Script', 'Parameters', 'RawMesh', 'LabelEdits', 'FaceFlips', 'LampFunctions', 'LampSources', ...
    'Mesh', 'Levels', 'Outline', 'Journal', 'Answers', 'BuildRecord', 'Stage1'};
% (the files fcn_CarMesh3D_recordFingerprints watches, in its order)
watchedNames = {'Labels', 'Flips', 'Script', 'Parameters', 'RawMesh', 'Mesh'};
% (the plain flags of ruling RL19: each gets a twin ...Known)
flagNames = {'inLibrary', 'isWorkingCopy', 'noWorkingCopy', 'workingCopyWithChanges', 'meshExists', 'noMesh', 'libraryUnchanged', 'importInputsExist'};
allFalse = cell2struct(repmat({false}, numel(fileNames), 1), fileNames(:), 1);
allEmptyText = cell2struct(repmat({''}, numel(fileNames), 1), fileNames(:), 1);
watchedFalse = cell2struct(repmat({false}, numel(watchedNames), 1), watchedNames(:), 1);
watchedEmptyText = cell2struct(repmat({''}, numel(watchedNames), 1), watchedNames(:), 1);
oneForm = struct('FlagAsked', false, 'FlagMesh', false, 'Base', '', 'FlagFallback', false, 'Reason', '', 'BuildRecord', '');
oneGate = struct('Key', '', 'Ran', false, 'Pass', false, 'CheckText', '', 'Fingerprint', '', ...
    'Answer', '', 'AnswerFingerprint', '', 'Who', '', 'When', '', 'FlagSkipped', false, 'Problem', '', 'Note', '');
gates = [oneGate, oneGate];
gates(1).Key = 'lampsAndGlass';
gates(2).Key = 'faceDirections';
flags = struct();
for ith_flag = 1:numel(flagNames)
    flags.(flagNames{ith_flag}) = false;
    flags.([flagNames{ith_flag} 'Known']) = false;
end

facts = struct();
facts.Kind = 'other';
facts.KindFrom = '';
facts.ID = vehicleID;
facts.Folder = folder;
facts.SetAsideTime = '';
facts.Depth = depth;
facts.FlagSteady = false;
facts.Files = struct('Exists', allFalse, 'Readable', allFalse, 'Checked', allEmptyText, ...
    'MeshForms', struct('Raw', oneForm, 'Stage1', oneForm, 'Built', oneForm, 'Labeled', oneForm, 'Display', oneForm));
% (was the stage-1 cache made from what the folder holds now? Provisional, Q180)
facts.Stage1Cache = struct('FlagKnown', false, 'FlagInputsDiffer', false, 'InputsThatDiffer', {cell(1, 0)});
facts.Fingerprints = watchedEmptyText;
facts.FingerprintsUnreadable = cell(1, 0);
facts.FlagFingerprintsKnown = false;
facts.BuildRecord = [];
facts.BuildRecordExists = false;
facts.FlagBuildRecordKnown = false;
facts.ScriptReplaysFlips = false;
facts.ScriptFromBodyStyle = false;
facts.FlagScriptFactsKnown = false;
facts.Script = struct('FlagRead', false, 'FlagHoldsFlipCall', false, 'FlagFromBodyStyle', false, 'FlagFromBodyStyleKnown', false, 'Fingerprint', '');
facts.RawMeshNote = '';
facts.RawMeshExpectedKnown = false;
facts.LabelEdits = struct('Exists', false, 'Readable', false, 'FlagKnown', false, 'NumEdits', NaN, 'NumEmptyFilter', NaN);
facts.LabelFingerprintsKnown = false;
facts.LabelFingerprints = struct('Covers', '', 'Names', '');
facts.FaceFlips = struct('Exists', false, 'Readable', false, 'FlagNumSavedKnown', false, 'NumSaved', NaN, 'NumMissing', NaN, ...
    'CoversFingerprint', '', 'FlagRecordIsCurrent', false, 'FlagRecordIsCurrentKnown', false);
facts.RestedOn = struct('Flips', [], 'FlipsExists', false, 'FlipsReadable', false, 'FlagFlipsKnown', false, ...
    'Start', [], 'StartExists', false, 'StartReadable', false, 'FlagStartKnown', false);
facts.Answers = struct('Exists', false, 'Readable', false, 'FlagKnown', false);
facts.Gate = gates;
facts.Lamps = struct('FlagCountsKnown', false, 'NumLampFaces', NaN, 'NumWithoutKind', NaN, 'FlagEveryLampHasKind', false, ...
    'CountsMeshForm', '', 'FlagUnitsKnown', false, 'UnitsFromLabels', {cell(1, 0)}, 'UnitsInFile', {cell(1, 0)});
facts.Review = struct('FlagApproved', false, 'NumReviewAnswered', NaN, 'FlagAnswersMatch', false, 'FlagAnswersMatchKnown', false, ...
    'NotKnownChecks', {cell(1, 0)}, 'MeshForm', '', 'FlagSkipped', false, 'FlagRestedOnMatches', false, 'FlagRestedOnKnown', false);
% (the fingerprint each review question's answer would rest on now: no
% entry until the review's checks are run, at depth 'full'. Ruling RL78.
% Set by itself: struct() would spread a structure array over entries.)
facts.Review.QuestionFingerprints = fcn_INTERNAL_questionFingerprints([], '');
facts.AnswerKeys = cell(1, 0);
facts.Commit = struct('ChangedFiles', {cell(1, 0)}, 'OnlyInLibrary', {cell(1, 0)}, 'Unreadable', {cell(1, 0)}, 'FlagChangedFilesKnown', false, ...
    'FlagLibraryChanged', false, 'FlagLibraryChangedKnown', false);
facts.Library = struct('FlagGiven', false, 'FlagSameAsFolder', false, 'FlagKnown', false, 'Folder', '', 'Fingerprints', watchedEmptyText, ...
    'FingerprintsUnreadable', {cell(1, 0)}, 'ChangedSinceStart', watchedFalse, 'ComparedWithStart', watchedFalse, ...
    'DiffersFromFolder', watchedFalse, 'NotInStart', {cell(1, 0)}, 'FolderFingerprintAtStart', '', 'FolderFingerprint', '', ...
    'FlagFolderFingerprintKnown', false);
facts.WorkingCopy = struct('FlagGiven', false, 'FlagKnown', false, 'FlagExists', false, 'FlagParentExists', false, 'Folder', '');
facts.Flags = flags;
facts.NotKnown = cell(0, 2);
end % Ends fcn_INTERNAL_emptyFacts

%% fcn_INTERNAL_note
function notKnown = fcn_INTERNAL_note(notKnown, name, why)
% One more row of the list of facts that were not worked out: the twin's
% name, and why. A twin that has its row already keeps it.
if isempty(why)
    why = 'not worked out in this call';
end
if ~any(strcmp(notKnown(:, 1), name))
    notKnown(end+1, :) = {name, why};
end
end % Ends fcn_INTERNAL_note

%% fcn_INTERNAL_sweep
function notKnown = fcn_INTERNAL_sweep(facts, reason)
% NotKnown with a row for EVERY twin that says "not worked out": the
% twins that got no row where they were set get one here, with the
% general reason. EDIT HERE with a new fact that may be unknown: its
% name as the header writes it, and whether it is known.
flagNames = fieldnames(facts.Flags);
flagNames = flagNames(endsWith(flagNames, 'Known'))';
knownList = { ...
    'Stage1Cache.FlagKnown',                facts.Stage1Cache.FlagKnown; ...
    'Gate(2).Fingerprint',                  ~(facts.Gate(2).Ran && isempty(facts.Gate(2).Fingerprint)); ...
    'FlagFingerprintsKnown',                facts.FlagFingerprintsKnown; ...
    'FlagBuildRecordKnown',                 facts.FlagBuildRecordKnown; ...
    'FlagScriptFactsKnown',                 facts.FlagScriptFactsKnown; ...
    'RawMeshExpectedKnown',                 facts.RawMeshExpectedKnown; ...
    'LabelEdits.FlagKnown',                 facts.LabelEdits.FlagKnown; ...
    'LabelFingerprintsKnown',               facts.LabelFingerprintsKnown; ...
    'FaceFlips.FlagNumSavedKnown',          facts.FaceFlips.FlagNumSavedKnown; ...
    'FaceFlips.NumMissing',                 ~isnan(facts.FaceFlips.NumMissing); ...
    'FaceFlips.FlagRecordIsCurrentKnown',   facts.FaceFlips.FlagRecordIsCurrentKnown; ...
    'RestedOn.FlagFlipsKnown',              facts.RestedOn.FlagFlipsKnown; ...
    'RestedOn.FlagStartKnown',              facts.RestedOn.FlagStartKnown; ...
    'Answers.FlagKnown',                    facts.Answers.FlagKnown; ...
    'Gate(1).Ran',                          facts.Gate(1).Ran; ...
    'Gate(2).Ran',                          facts.Gate(2).Ran; ...
    'Lamps.FlagCountsKnown',                facts.Lamps.FlagCountsKnown; ...
    'Lamps.FlagUnitsKnown',                 facts.Lamps.FlagUnitsKnown; ...
    'Review.NumReviewAnswered',             ~isnan(facts.Review.NumReviewAnswered); ...
    'Review.FlagAnswersMatchKnown',         facts.Review.FlagAnswersMatchKnown; ...
    'Review.FlagRestedOnKnown',             facts.Review.FlagRestedOnKnown; ...
    'Commit.FlagChangedFilesKnown',         facts.Commit.FlagChangedFilesKnown; ...
    'Commit.FlagLibraryChangedKnown',       facts.Commit.FlagLibraryChangedKnown; ...
    'Library.FlagKnown',                    facts.Library.FlagKnown; ...
    'Library.FlagFolderFingerprintKnown',   facts.Library.FlagFolderFingerprintKnown; ...
    'WorkingCopy.FlagKnown',                facts.WorkingCopy.FlagKnown};
for ith_flag = 1:numel(flagNames)
    knownList(end+1, :) = {['Flags.' flagNames{ith_flag}], facts.Flags.(flagNames{ith_flag})}; %#ok<AGROW>
end
notKnown = facts.NotKnown;
for ith_row = 1:size(knownList, 1)
    if ~knownList{ith_row, 2}
        notKnown = fcn_INTERNAL_note(notKnown, knownList{ith_row, 1}, reason);
    end
end
end % Ends fcn_INTERNAL_sweep

%% fcn_INTERNAL_cellText
function textOut = fcn_INTERNAL_cellText(answers, columnName, row)
% One cell of the answers table as text; '' when the table has no such
% column
textOut = '';
if ismember(columnName, answers.Properties.VariableNames)
    textOut = char(string(answers.(columnName)(row)));
end
end % Ends fcn_INTERNAL_cellText

%% fcn_INTERNAL_restedOnMatches
function [flagMatches, flagKnown] = fcn_INTERNAL_restedOnMatches(answers, summary)
% Are the answers the review's decision rested on the answers now?
% flagKnown: the summary is a decision that holds the answers it rested
% on (a table with Key, Answer and Fingerprint). flagMatches: the rows
% that hold an answer are the same in both: the same keys, each with the
% same answer and the same fingerprint. Who answered and when, and the
% rows with no answer, do not count.
flagMatches = false;
neededColumns = {'Key', 'Answer', 'Fingerprint'};
flagKnown = isstruct(summary) && isscalar(summary) && isfield(summary, 'RestedOn') && istable(summary.RestedOn) ...
    && all(ismember(neededColumns, summary.RestedOn.Properties.VariableNames));
if flagKnown
    flagMatches = isequal(fcn_INTERNAL_answerLines(answers), fcn_INTERNAL_answerLines(summary.RestedOn));
end
end % Ends fcn_INTERNAL_restedOnMatches

%% fcn_INTERNAL_questionFingerprints
function questionFingerprints = fcn_INTERNAL_questionFingerprints(checkFacts, standInWhyNot)
% facts.Review.QuestionFingerprints (ruling RL78): for each question of
% the review, the fingerprint an answer to it would rest on now, from
% what fcn_CarMesh3D_meshReviewFingerprints gave for each question
% (checkFacts, its output Checks; [] for none: the list is then 1 x 0).
% standInWhyNot: '' when the mesh the checks were run on is the mesh the
% review shows; else why it is a stand-in: no fingerprint made on a
% stand-in is given, and every entry is "not known" with that reason.
oneQuestion = struct('Assessment', '', 'Key', '', 'FlagKnown', false, 'Fingerprint', '', 'Reason', '');
questionFingerprints = repmat(oneQuestion, 1, numel(checkFacts));
for ith_question = 1:numel(checkFacts)
    questionFingerprints(ith_question).Assessment = char(checkFacts(ith_question).Assessment);
    questionFingerprints(ith_question).Key = char(checkFacts(ith_question).Key);
    fingerprintNow = char(checkFacts(ith_question).Fingerprint);
    if ~isempty(standInWhyNot)
        questionFingerprints(ith_question).Reason = standInWhyNot;
    elseif isequal(checkFacts(ith_question).FlagKnown, true) && ~isempty(fingerprintNow)
        questionFingerprints(ith_question).FlagKnown = true;
        questionFingerprints(ith_question).Fingerprint = fingerprintNow;
    else
        questionFingerprints(ith_question).Reason = char(checkFacts(ith_question).Reason);
        if isempty(questionFingerprints(ith_question).Reason)
            questionFingerprints(ith_question).Reason = 'the check gave no fingerprint';
        end
    end
end
end % Ends fcn_INTERNAL_questionFingerprints

%% fcn_INTERNAL_answerLines
function lines = fcn_INTERNAL_answerLines(answers)
% Each answered row of an answers table as one text, key | answer |
% fingerprint, sorted (a column of strings)
flagAnswered = strlength(string(answers.Answer)) > 0;
lines = sort(string(answers.Key(flagAnswered)) + " | " + string(answers.Answer(flagAnswered)) + " | " + string(answers.Fingerprint(flagAnswered)));
lines = reshape(lines, [], 1);
end % Ends fcn_INTERNAL_answerLines

%% fcn_INTERNAL_runCheck
function gate = fcn_INTERNAL_runCheck(gate, assessFunction, vehicleMesh, vehicleID)
% The automatic half of one gate: the gate's assessment function in its
% check mode, given the mesh (not the folder, so that it reads no file
% itself). The mesh is handed over in the structure the assessment
% functions take in place of a folder (ID, Files, Mesh, as
% fcn_CarMesh3D_reviewInput makes it); Files is left with no field, so
% that the assessment looks for no file. A check that cannot run is not
% an error here: Ran stays false and Problem says why.
if isempty(vehicleMesh)
    gate.Problem = 'There is no mesh to check.';
    return;
end
given = struct('ID', vehicleID, 'Name', vehicleID, 'Files', struct(), 'Mesh', vehicleMesh, 'MeshSource', '', 'BodyStyle', '');
try
    checked = assessFunction(given, 'Mode', 'check', 'FigNum', -1);
    gate.Pass = logical(checked.Pass);
    gate.CheckText = char(checked.CheckText);
    gate.Fingerprint = char(checked.Fingerprint);
    gate.Ran = true;
catch checkError
    gate.Problem = sprintf('The check could not run: %s', checkError.message);
end
end % Ends fcn_INTERNAL_runCheck
